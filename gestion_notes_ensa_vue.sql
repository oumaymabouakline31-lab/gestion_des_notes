-- Binôme 1 : vues avancées (Chapitre 4) — à exécuter APRÈS la table notes (partie du binôme)
USE gestion_notes_ensao;

-- Relevé officiel : une ligne par note, avec la classe de l'étudiant POUR CETTE ANNÉE
-- (utiliser WHERE etudiant_id = ... AND annee_universitaire = ... ; sans filtre d'année = tout l'historique)
CREATE OR REPLACE VIEW vue_bulletin_etudiant AS
SELECT
    e.id AS etudiant_id,
    e.cne,
    CONCAT(u.nom, ' ', u.prenom) AS nom_complet,
    c.nom_classe,
    m.intitule AS module,
    n.session,
    n.note_cc,
    n.note_tp,
    n.note_exam,
    n.note_rattrapage,
    n.moyenne_finale,
    n.statut,
    n.annee_universitaire,
    m.semestre_id
FROM notes n
JOIN etudiants    e  ON e.id = n.etudiant_id
JOIN utilisateurs u  ON u.id = e.user_id
JOIN inscriptions i  ON i.etudiant_id = n.etudiant_id AND i.annee_universitaire = n.annee_universitaire
JOIN classes      c  ON c.id = i.classe_id
JOIN modules      m  ON m.id = n.module_id;

-- Historique : un résumé par étudiant et par année (classe, moyenne, statuts des modules)
CREATE OR REPLACE VIEW vue_historique_etudiant AS
SELECT
    e.id AS etudiant_id,
    e.cne,
    CONCAT(u.nom, ' ', u.prenom) AS nom_complet,
    i.annee_universitaire,
    cy.nom_cycle,
    c.nom_classe,
    COUNT(n.id)                      AS nb_modules,
    ROUND(AVG(n.moyenne_finale), 2)  AS moyenne_annee,
    COALESCE(SUM(n.statut = 'V'), 0)    AS nb_valides,
    COALESCE(SUM(n.statut = 'RAT'), 0)  AS nb_rattrapage,
    COALESCE(SUM(n.statut = 'COMP'), 0) AS nb_compensation,
    COALESCE(SUM(n.statut = 'RED'), 0)  AS nb_redouble
FROM inscriptions i
JOIN etudiants    e  ON e.id = i.etudiant_id
JOIN utilisateurs u  ON u.id = e.user_id
JOIN classes      c  ON c.id = i.classe_id
JOIN cycles       cy ON cy.id = c.cycle_id
LEFT JOIN notes   n  ON n.etudiant_id = i.etudiant_id AND n.annee_universitaire = i.annee_universitaire
GROUP BY e.id, e.cne, u.nom, u.prenom, i.annee_universitaire, cy.nom_cycle, c.nom_classe;

CREATE OR REPLACE VIEW vue_profil_etudiant AS
SELECT
    e.id AS etudiant_id,
    u.email,
    e.cne,
    CONCAT(u.nom, ' ', u.prenom) AS nom_complet,
    i.annee_universitaire,
    cy.nom_cycle,
    c.nom_classe,
    f.code_filiere
FROM etudiants e
JOIN utilisateurs u ON u.id = e.user_id
JOIN inscriptions i ON i.etudiant_id = e.id
JOIN classes c ON c.id = i.classe_id
JOIN cycles cy ON cy.id = c.cycle_id
LEFT JOIN filieres f ON f.id = c.filiere_id;

-- ===== Compensation annuelle =====
-- Les points manquants sont pris sur le meilleur module validé, sans le faire passer sous le seuil.
DROP PROCEDURE IF EXISTS sp_compensation;
DELIMITER //
CREATE PROCEDURE sp_compensation(IN p_annee VARCHAR(9))
BEGIN
    DECLARE v_id, v_etudiant, v_donneur INT;
    DECLARE v_moyenne, v_seuil, v_besoin, v_max DECIMAL(5,2);
    DECLARE fini INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT n.id, n.etudiant_id, n.moyenne_finale, IF(cy.nom_cycle = 'Preparatoire', 10, 12)
        FROM notes n
        JOIN modules m ON m.id = n.module_id
        JOIN classes c ON c.id = m.classe_id
        JOIN cycles cy ON cy.id = c.cycle_id
        WHERE n.annee_universitaire = p_annee AND n.statut = 'COMP' AND n.verrouille = FALSE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET fini = 1;

    OPEN cur;
    boucle: LOOP
        FETCH cur INTO v_id, v_etudiant, v_moyenne, v_seuil;
        IF fini = 1 THEN
            LEAVE boucle;
        END IF;

        SET v_besoin = v_seuil - v_moyenne;
        SET v_donneur = NULL;

        SELECT id, moyenne_finale INTO v_donneur, v_max FROM notes
        WHERE etudiant_id = v_etudiant AND annee_universitaire = p_annee
          AND statut = 'V' AND verrouille = FALSE
        ORDER BY moyenne_finale DESC
        LIMIT 1;
        SET fini = 0;  -- "aucun module validé" ne doit pas arrêter la boucle

        IF v_donneur IS NOT NULL AND v_max - v_seuil >= v_besoin THEN
            INSERT INTO historique_notes (note_id, champ_modifie, ancienne_note, nouvelle_note, modifie_par)
            VALUES (v_donneur, 'moyenne_finale', v_max, v_max - v_besoin, USER()),
                   (v_id, 'moyenne_finale', v_moyenne, v_seuil, USER());

            UPDATE notes SET moyenne_finale = v_max - v_besoin WHERE id = v_donneur;
            UPDATE notes SET moyenne_finale = v_seuil, statut = 'V' WHERE id = v_id;
        END IF;
    END LOOP;
    CLOSE cur;
END //
DELIMITER ;