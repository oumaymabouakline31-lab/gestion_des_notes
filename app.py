import streamlit as st
from mysql.connector import Error
from db import get_connection
from etudiant import espace_etudiant
from admin import espace_admin

st.set_page_config(page_title="ENSAO Notes", page_icon="🎓", layout="wide")

for cle, valeur in [
    ("role", None),
    ("user", ""),
    ("password", ""),
    ("email", ""),
    ("cne", ""),
    ("nom_complet", ""),
    ("professeur_id", None),
]:
    if cle not in st.session_state:
        st.session_state[cle] = valeur

MYSQL_ROLES = {
    "etudiant": ("Étudiant", "etudiant_ensao", "etudiant_ensao"),
    "professeur": ("Professeur", "prof_ensao", "prof_ensao"),
    "admin": ("Admin", "admin_ensao", "admin_ensao"),
}

def page_connexion():
    st.title("🎓 ENSA Oujda — Plateforme de Gestion des Notes")
    st.caption("Authentification par **Email académique & Mot de passe**")

    col1, col2, col3 = st.columns([1, 2, 1])
    with col2:
        st.subheader("Connexion au Portail")
        with st.form("form_login"):
            email = st.text_input("Email académique (@ump.ac.ma) :", placeholder="*******@ump.ac.ma")
            mdp = st.text_input("Mot de passe :", type="password", placeholder="********************")
            submit = st.form_submit_button("Se connecter", type="primary", use_container_width=True)

        if submit:
            email = email.strip()
            if not email or not mdp:
                st.warning("Veuillez saisir votre email et votre mot de passe.")
                return

            auth_conn = get_connection("auth_ensao", "auth_ensao")
            if not auth_conn:
                st.error("Impossible de joindre le service d'authentification.")
                return

            row = None
            cursor = auth_conn.cursor()
            try:
                cursor.callproc("sp_authentifier", (email, mdp))
                for result in cursor.stored_results():
                    row = result.fetchone()
                    break
            except Error as e:
                st.error(f"Erreur d'authentification : {e}")
                return
            finally:
                cursor.close()
                auth_conn.close()

            if not row:
                st.error("Email ou mot de passe incorrect.")
                return

            _user_id, nom, prenom, email_db, _login_cne, role_db, cne_db, prof_id_db = row
            label_role, mysql_user, mysql_pass = MYSQL_ROLES[role_db]

            test_conn = get_connection(mysql_user, mysql_pass)
            if not test_conn:
                st.error(f"Impossible de se connecter au rôle MySQL '{mysql_user}'.")
                return
            test_conn.close()

            st.session_state.role = label_role
            st.session_state.user = mysql_user
            st.session_state.password = mysql_pass
            st.session_state.email = email_db
            st.session_state.cne = cne_db or ""
            st.session_state.nom_complet = f"{prenom} {nom}"
            st.session_state.professeur_id = prof_id_db
            st.rerun()

def espace_professeur(conn):
    st.title("📝 Espace Professeur — Saisie & Modification")

    professeur_id = st.session_state.get("professeur_id")
   
    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("""
            SELECT m.id, m.code_module, m.intitule,
                   m.coef_cc, m.coef_tp, m.coef_exam,
                   c.id AS classe_id, c.nom_classe,
                   COALESCE(f.code_filiere, 'Préparatoire') AS filiere,
                   a.annee_universitaire
            FROM affectations a
            JOIN modules m ON a.module_id = m.id
            JOIN classes c ON m.classe_id = c.id
            LEFT JOIN filieres f ON c.filiere_id = f.id
            WHERE a.professeur_id = %s
            ORDER BY filiere, c.nom_classe, m.code_module
        """, (professeur_id,))
        modules = cursor.fetchall()
    except Error as e:
        st.error(f"Erreur MySQL : {e}")
        return
    finally:
        cursor.close()

    if not modules:
        st.warning("Aucun module ne vous est affecté.")
        return

    classes_map = {f"{m['filiere']} — {m['nom_classe']}": m["classe_id"] for m in modules}
    classe_label = st.selectbox("Choisir la Filière / Classe :", list(classes_map.keys()))
    classe_id_sel = classes_map[classe_label]
    modules_classe = [m for m in modules if m["classe_id"] == classe_id_sel]

    cursor = conn.cursor(dictionary=True)
    try:
        cursor.execute("""
            SELECT DISTINCT e.id, e.cne, e.code_apogee, CONCAT(u.nom, ' ', u.prenom) AS nom_complet
            FROM etudiants e
            JOIN utilisateurs u ON e.user_id = u.id
            JOIN inscriptions i ON i.etudiant_id = e.id
            WHERE i.classe_id = %s
            ORDER BY nom_complet
        """, (classe_id_sel,))
        etudiants = cursor.fetchall()

        cursor.execute("""
            SELECT n.id, e.cne, e.code_apogee, CONCAT(u.nom, ' ', u.prenom) AS etudiant,
                   c.nom_classe AS classe, m.code_module, m.intitule AS module,
                   n.annee_universitaire, n.session,
                   n.note_cc, n.note_tp, n.note_exam, n.note_rattrapage,
                   n.moyenne_finale, n.statut, n.verrouille
            FROM notes n
            JOIN etudiants e ON n.etudiant_id = e.id
            JOIN utilisateurs u ON e.user_id = u.id
            JOIN modules m ON n.module_id = m.id
            JOIN classes c ON m.classe_id = c.id
            JOIN affectations a
              ON a.module_id = m.id AND a.annee_universitaire = n.annee_universitaire
            WHERE a.professeur_id = %s AND m.classe_id = %s
            ORDER BY m.code_module, e.cne
        """, (professeur_id, classe_id_sel))
        notes = cursor.fetchall()
    except Error as e:
        st.error(f"Erreur MySQL : {e}")
        return
    finally:
        cursor.close()

    tab1, tab2, tab3 = st.tabs(["📋 Liste des Notes", "➕ Ajouter une Note", "✏️ Modifier une Note"])

    with tab1:
        recherche = st.text_input("🔎 Rechercher par CNE ou Code Apogée", placeholder="Ex: H00000006 ou APOG006")

        lignes = [
            {
                "CNE": n["cne"],
                "Apogée": n["code_apogee"],
                "Étudiant": n["etudiant"],
                "Classe": n["classe"],
                "Module": n["module"],
                "Session": n["session"],
                "CC": n["note_cc"],
                "TP": n["note_tp"],
                "Exam": n["note_exam"],
                "Rattrapage": n["note_rattrapage"],
                "Moyenne": n["moyenne_finale"],
                "Statut": n["statut"] or "—",
                "État": "🔒 Verrouillée" if n["verrouille"] else "🔓 Modifiable",
            }
            for n in notes
        ]

        deja_saisis = {(n["cne"], n["code_module"]) for n in notes}
        for m in modules_classe:
            for e in etudiants:
                if (e["cne"], m["code_module"]) not in deja_saisis:
                    lignes.append({
                        "CNE": e["cne"],
                        "Apogée": e["code_apogee"],
                        "Étudiant": e["nom_complet"],
                        "Classe": m["nom_classe"],
                        "Module": m["intitule"],
                        "Session": "—",
                        "CC": None,
                        "TP": None,
                        "Exam": None,
                        "Rattrapage": None,
                        "Moyenne": None,
                        "Statut": "—",
                        "État": "⏳ À saisir",
                    })

        notes_filtrees = [
            r for r in lignes
            if not recherche.strip()
            or recherche.strip().lower() in r["CNE"].lower()
            or recherche.strip().lower() in r["Apogée"].lower()
        ]

        if not notes_filtrees:
            st.info("Aucune note pour cette classe.")
        else:
            st.dataframe(notes_filtrees, use_container_width=True, hide_index=True)

    with tab2:
        mod_map = {f"{m['code_module']} — {m['intitule']}": m for m in modules_classe}
        c1, c2 = st.columns(2)
        mod_label = c1.selectbox("Module", list(mod_map.keys()))
        mod = mod_map[mod_label]

        deja_notes_module = {n["cne"] for n in notes if n["code_module"] == mod["code_module"]}
        etudiants_sans_note = [e for e in etudiants if e["cne"] not in deja_notes_module]

        if not etudiants_sans_note:
            st.info("Tous les étudiants ont déjà une note pour ce module.")
        else:
            etu_map = {f"{e['cne']} — {e['nom_complet']}": e["id"] for e in etudiants_sans_note}
            etu_label = c2.selectbox("Étudiant (CNE)", list(etu_map.keys()))

            with st.form("form_ajout_note"):
                c3, c4, c5 = st.columns(3)
                note_cc = c3.number_input("Note CC", 0.0, 20.0, 12.0, 0.25)
                has_tp = float(mod["coef_tp"] or 0) > 0
                note_tp = c4.number_input("Note TP", 0.0, 20.0, 14.0, 0.25) if has_tp else None
                if not has_tp:
                    c4.info("Sans TP (NULL)")
                note_exam = c5.number_input("Note Exam", 0.0, 20.0, 13.0, 0.25)
                session = st.selectbox("Session", ["Normale", "Rattrapage"])

                if st.form_submit_button("Ajouter la note", type="primary"):
                    cursor = conn.cursor()
                    try:
                        cursor.execute(
                            """
                            INSERT INTO notes (etudiant_id, module_id, annee_universitaire,
                                               note_cc, note_tp, note_exam, session)
                            VALUES (%s, %s, %s, %s, %s, %s, %s)
                            """,
                            (etu_map[etu_label], mod["id"], mod["annee_universitaire"],
                             note_cc, note_tp, note_exam, session),
                        )
                        conn.commit()
                        st.success("Note ajoutée avec succès !")
                        st.rerun()
                    except Error as e:
                        conn.rollback()
                        st.error(f"Erreur MySQL : {e}")
                    finally:
                        cursor.close()

    with tab3:
        notes_modif = [n for n in notes if not n["verrouille"]]
        if not notes_modif:
            st.info("Aucune note modifiable dans cette classe.")
        else:
            note_map = {
                f"{n['cne']} — {n['etudiant']} | {n['module']}": n
                for n in notes_modif
            }
            note = note_map[st.selectbox("Choisir la note à modifier", list(note_map.keys()))]
            note_id = note["id"]

            c1, c2 = st.columns(2)
            champ = c1.selectbox("Champ à modifier", ["note_cc", "note_tp", "note_exam", "note_rattrapage"])
            nouvelle_note = c2.number_input("Nouvelle note", 0.0, 20.0, float(note[champ] or 0.0), 0.25)

            if st.button("Enregistrer", type="primary"):
                cursor = conn.cursor()
                try:
                    if conn.in_transaction:
                        conn.rollback()
                    conn.start_transaction()
                    cursor.execute(f"SELECT {champ}, verrouille FROM notes WHERE id = %s FOR UPDATE", (note_id,))
                    row = cursor.fetchone()
                    if row is None or row[1]:
                        conn.rollback()
                        st.error("Note introuvable ou verrouillée : modification annulée !")
                    elif row[0] is not None and float(row[0]) == float(nouvelle_note):
                        conn.rollback()
                        st.info("La nouvelle note est identique à l'ancienne.")
                    else:
                        ancienne_note = row[0]
                        cursor.execute(
                            f"UPDATE notes SET {champ} = %s WHERE id = %s AND verrouille = FALSE",
                            (nouvelle_note, note_id),
                        )
                        cursor.execute(
                            """
                            INSERT INTO historique_notes (note_id, champ_modifie, ancienne_note, nouvelle_note, modifie_par)
                            VALUES (%s, %s, %s, %s, CURRENT_USER())
                            """,
                            (note_id, champ, ancienne_note, nouvelle_note),
                        )
                        conn.commit()
                        st.success(f"Note modifiée ({ancienne_note} → {nouvelle_note}) et enregistrée dans l'audit !")
                        st.rerun()
                except Error as e:
                    conn.rollback()
                    st.error(f"Erreur MySQL : {e}")
                finally:
                    cursor.close()

if st.session_state.role is None:
    page_connexion()
else:
    with st.sidebar:
        st.markdown("## 🎓 ENSAO Notes")
        st.info(
            f"**{st.session_state.nom_complet}**\n\n"
            f"Profil : **{st.session_state.role}**\n\n"
            f"Rôle : `{st.session_state.user}`"
        )
        if st.button("🚪 Déconnexion", use_container_width=True):
            for cle in ("role", "user", "password", "email", "cne", "nom_complet", "professeur_id"):
                st.session_state[cle] = None if cle in ("role", "professeur_id") else ""
            st.rerun()

    conn = get_connection(st.session_state.user, st.session_state.password)
    if conn:
        try:
            if st.session_state.role == "Étudiant":
                espace_etudiant(conn)
            elif st.session_state.role == "Professeur":
                espace_professeur(conn)
            elif st.session_state.role == "Admin":
                espace_admin(conn)
        finally:
            conn.close()
