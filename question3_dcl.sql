USE gestion_notes_ensao;

CREATE USER IF NOT EXISTS 'admin_ensao'@'localhost' IDENTIFIED BY 'admin_ensao';
CREATE USER IF NOT EXISTS 'prof_ensao'@'localhost' IDENTIFIED BY 'prof_ensao';
CREATE USER IF NOT EXISTS 'etudiant_ensao'@'localhost' IDENTIFIED BY 'etudiant_ensao';

GRANT ALL PRIVILEGES ON gestion_notes_ensao.* TO 'admin_ensao'@'localhost'
WITH GRANT OPTION;

GRANT SELECT, INSERT ON gestion_notes_ensao.notes TO 'prof_ensao'@'localhost';

GRANT UPDATE (note_cc, note_tp, note_exam, note_rattrapage, session)
    ON gestion_notes_ensao.notes TO 'prof_ensao'@'localhost';

GRANT INSERT ON gestion_notes_ensao.historique_notes TO 'prof_ensao'@'localhost';

GRANT SELECT ON gestion_notes_ensao.etudiants TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.modules TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.semestres TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.filieres TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.classes TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.cycles TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.affectations TO 'prof_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.inscriptions TO 'prof_ensao'@'localhost';
GRANT SELECT (id, nom, prenom, email, login_cne, role)
    ON gestion_notes_ensao.utilisateurs TO 'prof_ensao'@'localhost';

GRANT SELECT ON gestion_notes_ensao.vue_bulletin_etudiant TO 'etudiant_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.vue_profil_etudiant TO 'etudiant_ensao'@'localhost';
GRANT SELECT ON gestion_notes_ensao.vue_historique_etudiant TO 'etudiant_ensao'@'localhost';

FLUSH PRIVILEGES;
