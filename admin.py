import streamlit as st
from mysql.connector import Error

REQUETES = {
    "Étudiants": """
        SELECT e.cne, e.code_apogee, u.nom, u.prenom, u.email
        FROM inscriptions i
        JOIN etudiants e ON e.id = i.etudiant_id
        JOIN utilisateurs u ON u.id = e.user_id
        WHERE i.classe_id = %s AND i.annee_universitaire = %s
        ORDER BY u.nom, u.prenom
    """,
    "Professeurs": """
        SELECT u.nom, u.prenom, p.departement, u.email, m.intitule AS module
        FROM affectations a
        JOIN professeurs p ON p.id = a.professeur_id
        JOIN utilisateurs u ON u.id = p.user_id
        JOIN modules m ON m.id = a.module_id
        WHERE m.classe_id = %s AND a.annee_universitaire = %s
        ORDER BY u.nom, m.intitule
    """,
    "Modules": """
        SELECT code_module, intitule, semestre_id, coef_cc, coef_tp, coef_exam
        FROM modules
        WHERE classe_id = %s
        ORDER BY semestre_id, code_module
    """,
    "Notes": """
        SELECT e.cne, u.nom, u.prenom, m.intitule, n.note_cc, n.note_tp,
               n.note_exam, n.note_rattrapage, n.moyenne_finale,
               n.statut, n.session, n.verrouille
        FROM notes n
        JOIN etudiants e ON e.id = n.etudiant_id
        JOIN utilisateurs u ON u.id = e.user_id
        JOIN modules m ON m.id = n.module_id
        WHERE m.classe_id = %s AND n.annee_universitaire = %s
        ORDER BY e.cne, m.intitule
    """,
}

# Comptages utilisés avant la délibération, la compensation et le verrouillage
SQL_COMPENSEES = """
    SELECT COUNT(*) AS total FROM historique_notes h
    JOIN notes n ON n.id = h.note_id
    WHERE h.champ_modifie = 'moyenne_finale' AND n.annee_universitaire = %s
"""
SQL_VERROUILLEES = """
    SELECT COUNT(*) AS total FROM notes
    WHERE annee_universitaire = %s AND verrouille = TRUE
"""
SQL_NON_TERMINEES = """
    SELECT COUNT(*) AS total FROM notes
    WHERE annee_universitaire = %s AND (statut IS NULL OR statut = 'RAT')
"""


def compter(cursor, requete, annee):
    cursor.execute(requete, (annee,))
    return cursor.fetchone()["total"]


def liste_annees(cursor):
    cursor.execute("SELECT libelle FROM annees_universitaires ORDER BY libelle DESC")
    resultats = cursor.fetchall()

    annees = []
    for ligne in resultats:
        annees.append(ligne["libelle"])

    return annees


def choisir_classe_annee(cursor):
    cursor.execute("SELECT id, nom_classe FROM classes ORDER BY nom_classe")
    resultats = cursor.fetchall()

    classes = {}
    for ligne in resultats:
        classes[ligne["nom_classe"]] = ligne["id"]

    col1, col2 = st.columns(2)
    nom = col1.selectbox("Classe", list(classes))
    annees = liste_annees(cursor)
    annee = col2.selectbox("Année", annees)

    id_classe = classes[nom]
    return id_classe, annee


def espace_admin(conn):
    st.title(" Espace administrateur ENSAO")
    menu = st.sidebar.radio(
        "Menu administrateur",
        [
            "Accueil",
            "Étudiants",
            "Professeurs",
            "Modules",
            "Notes",
            "Délibération",
            "Journal d'Audit"
        ]
    )
    cursor = conn.cursor(dictionary=True)
    try:
        if menu == "Accueil":
            st.header("Tableau de bord")
            totals = {}
            for table, key in [
                ("etudiants", "Étudiants"), ("professeurs", "Professeurs"),
                ("classes", "Classes"), ("modules", "Modules")
            ]:
                cursor.execute(f"SELECT COUNT(*) AS total FROM {table}")
                totals[key] = cursor.fetchone()["total"]

            col1, col2, col3, col4 = st.columns(4)
            col1.metric("Étudiants", totals[0])
            col2.metric("Professeurs", totals[1])
            col3.metric("Classes", totals[2])
            col4.metric("Modules", totals[3])

        elif menu in ("Étudiants", "Professeurs", "Modules", "Notes"):
            st.header(f"{menu} par classe")
            classe_id, annee = choisir_classe_annee(cursor)
            requete, params = REQUETES[menu], (classe_id, annee)
            if menu == "Modules":
                params = (classe_id,)
            cursor.execute(requete, params)
            lignes = cursor.fetchall()
            if lignes:
                st.dataframe(lignes, use_container_width=True, hide_index=True)
            else:
                st.info("Aucun résultat pour cette classe.")

        elif menu == "Délibération":
            st.header("Délibération du Semestre & Verrouillage")

            col1, col2 = st.columns(2)
            semestre_id = col1.selectbox("Semestre", [1, 2])
            annee = col2.selectbox("Année", liste_annees(cursor))

            if st.button(" Lancer la délibération", type="primary"):
                if compter(cursor, SQL_COMPENSEES, annee):
                    st.error("Compensation deja faite : relancez plutot la compensation annuelle.")
                else:
                    cursor.callproc("sp_deliberation_semestre", (semestre_id, annee))
                    conn.commit()
                    st.success("Deliberation effectuee.")

            if st.button("Compensation annuelle"):
                if compter(cursor, SQL_VERROUILLEES, annee):
                    st.error("Compensation impossible : l'année est verrouillée.")
                else:
                    for semestre in (1, 2):
                        cursor.callproc("sp_deliberation_semestre", (semestre, annee))
                    cursor.callproc("sp_compensation", (annee,))
                    conn.commit()
                    st.success("Compensation effectuee.")

            confirmation = st.checkbox("Je confirme le verrouillage définitif de l'annee")
            if st.button(" Verrouiller l'annee", disabled=not confirmation):
                if compter(cursor, SQL_NON_TERMINEES, annee):
                    st.error("Des notes sont non délibérées ou en attente de rattrapage.")
                else:
                    cursor.execute(
                        "UPDATE notes SET verrouille = TRUE "
                        "WHERE annee_universitaire = %s AND verrouille = FALSE", (annee,))
                    conn.commit()
                    st.success(f"{cursor.rowcount} note(s) verrouillée(s).")

            st.subheader("Aperçu des notes du semestre")
            cursor.execute("""
                SELECT n.id, e.cne, m.code_module, m.intitule, n.session,
                       n.note_cc, n.note_tp, n.note_exam, n.note_rattrapage,
                       n.moyenne_finale, n.statut, n.verrouille
                FROM notes n
                JOIN etudiants e ON n.etudiant_id = e.id
                JOIN modules m ON n.module_id = m.id
                WHERE m.semestre_id = %s AND n.annee_universitaire = %s
                ORDER BY e.cne, m.code_module
            """, (semestre_id, annee))
            st.dataframe(cursor.fetchall(), use_container_width=True)

        elif menu == "Journal d'Audit":
            st.header(" Journal d'Audit ")
            cursor.execute("""
                SELECT id, note_id, champ_modifie, ancienne_note, nouvelle_note, modifie_par, date_modification
                FROM historique_notes
                ORDER BY date_modification DESC
            """)
            st.dataframe(cursor.fetchall(), use_container_width=True)

    except Error as exc:
        st.error(f"Erreur MySQL : {exc}")
    finally:
        cursor.close()