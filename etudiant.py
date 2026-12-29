import streamlit as st
from mysql.connector import Error


def espace_etudiant(connexion):
    email = (st.session_state.get("email") or "").strip()
    cne = (st.session_state.get("cne") or "").strip()
    if not email or not cne:
        st.error("Informations de connexion manquantes. Veuillez vous reconnecter.")
        return

    page = st.sidebar.radio(
        "Navigation étudiant",
        ["Accueil", "Mes notes", "Mes résultats", "Historique académique"]
    )
    cursor = connexion.cursor(dictionary=True)
    try:
        cursor.execute("""
            SELECT email, cne, nom_complet, annee_universitaire,
                   nom_cycle, nom_classe, code_filiere
            FROM vue_profil_etudiant
            WHERE email = %s
            ORDER BY annee_universitaire DESC
            LIMIT 1
        """, (email,))
        etudiant = cursor.fetchone()
        if not etudiant:
            st.warning("Aucun profil étudiant n'est associé à ce compte.")
            return

        cursor.execute("""
            SELECT cne, nom_complet, nom_classe, module, session,
                   note_cc, note_tp, note_exam, note_rattrapage,
                   moyenne_finale, statut
            FROM vue_bulletin_etudiant
            WHERE cne = %s AND annee_universitaire = %s
            ORDER BY module
        """, (cne, etudiant["annee_universitaire"]))
        notes = cursor.fetchall()

        if page == "Accueil":
            st.title(" Espace étudiant")
            st.caption("Bienvenue sur votre espace personnel ENSAO")
            st.subheader("Informations personnelles")
            a, b, c = st.columns(3)
            a.write("**Nom complet**")
            a.write(etudiant["nom_complet"])
            b.write("**Email académique**")
            b.write(etudiant["email"])
            c.write("**CNE**")
            c.write(etudiant["cne"])
            a.write("**Cycle**")
            a.write(etudiant["nom_cycle"])
            b.write("**Classe**")
            b.write(etudiant["nom_classe"])
            c.write("**Filière**")
            c.write(etudiant["code_filiere"] or "Préparatoire")
            st.divider()
            st.subheader("Tableau de bord")
            if not notes:
                st.info("Aucune note n'est encore disponible.")
            else:
                moyennes = []
                valides = 0
                rattrapages = 0

                for n in notes:
                    if n["moyenne_finale"] is not None:
                        moyennes.append(float(n["moyenne_finale"]))
                    if n["statut"] == "V":
                        valides += 1
                    elif n["statut"] == "RAT":
                        rattrapages += 1

                # calcul de la moyenne générale
                if moyennes:
                    moyenne = round(sum(moyennes) / len(moyennes), 2)
                    texte = f"{moyenne}/20"
                else:
                    texte = "Non disponible"

                x, y, z = st.columns(3)
                x.metric("Moyenne des modules", texte)
                y.metric("Modules validés", valides)
                z.metric("Modules en rattrapage", rattrapages)
                st.dataframe(notes, use_container_width=True)

        elif page == "Mes notes":
            st.title(" Mes notes ")
            if not notes:
                st.info("Aucune note disponible pour le moment.")
            for n in notes:
                with st.expander(str(n["module"])):
                    x, y = st.columns(2)
                    x.write(f'**Note CC :** {n["note_cc"]}')
                    y.write(f'**Note TP :** {n["note_tp"]}')
                    x.write(f'**Note examen :** {n["note_exam"]}')
                    y.write(f'**Note rattrapage :** {n["note_rattrapage"]}')
                    st.write(f'**Moyenne finale :** {n["moyenne_finale"]}')
                    statut = n["statut"]
                    if statut == "V":
                        st.success("Module validé")
                    elif statut == "RAT":
                        st.warning("Module en rattrapage")
                    elif statut == "RED":
                        st.error("Module non validé")
                    elif statut == "COMP":
                        st.info("Module en compensation")
                    else:
                        st.info("Résultat non disponible")

        elif page == "Mes résultats":
            st.title(" Mes résultats ")
            if not notes:
                st.info("Les résultats ne sont pas encore disponibles.")
            else:
                tableau = []
                moyennes = []

                # on parcourt les notes une par une
                for n in notes:
                    tableau.append({
                        "Module": n["module"],
                        "Moyenne finale": n["moyenne_finale"],
                        "Statut": n["statut"]
                    })
                    if n["moyenne_finale"] is not None:
                        moyennes.append(float(n["moyenne_finale"]))

                st.dataframe(tableau, use_container_width=True)

                if moyennes:
                    moyenne = round(sum(moyennes) / len(moyennes), 2)
                    st.metric("Moyenne des modules affichés", f"{moyenne}/20")

                st.caption("La décision officielle de passage ou de redoublement "
                           "doit être issue de la délibération.")

        elif page == "Historique académique":
            st.title(" Mon historique académique ")
            cursor.execute("""
                SELECT etudiant_id, cne, nom_complet, annee_universitaire,
                       nom_cycle, nom_classe, nb_modules, moyenne_annee,
                       nb_valides, nb_rattrapage, nb_compensation, nb_redouble
                FROM vue_historique_etudiant
                WHERE cne = %s
                ORDER BY annee_universitaire DESC
            """, (cne,))
            historique = cursor.fetchall()
            if historique:
                st.dataframe(historique, use_container_width=True)
            else:
                st.info("Aucun historique académique disponible.")

    except Error as exc:
        st.error(f"Erreur lors de la récupération des données : {exc}")
    finally:
        cursor.close()