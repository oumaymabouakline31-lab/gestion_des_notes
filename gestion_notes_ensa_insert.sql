USE gestion_notes_ensao;

GRANT SELECT ON gestion_notes_ensao.vue_profil_etudiant
TO 'etudiant_ensao'@'localhost';


GRANT SELECT
ON gestion_notes_ensao.vue_bulletin_etudiant
TO 'etudiant_ensao'@'localhost';

GRANT SELECT
ON gestion_notes_ensao.vue_historique_etudiant
TO 'etudiant_ensao'@'localhost';

INSERT INTO cycles (id, nom_cycle) VALUES
 (1,'Preparatoire'),
 (2,'Ingenieure');

INSERT INTO filieres (code_filiere, nom_filiere) VALUES
 ('IDSCC','Ingénierie Data Sciences et Cloud Computing'),
 ('ITIRC','Ingénierie des Technologies de l''Information et Réseaux de Communication'),
 ('SICS','Sécurité Informatique et Cyber Sécurité'),
 ('GC','Génie Civil'),
 ('GE','Génie Electrique'),
 ('GIND','Génie Industriel'),
 ('GI','Génie Informatique'),
 ('GSEIR','Génie des Systèmes Electronique, Informatique et Réseaux'),
 ('MGSI','Management et Gouvernance des Systèmes d''information');

INSERT INTO semestres (id, code_semestre, libelle) VALUES
 (1,'S1','Semestre 1'),
 (2,'S2','Semestre 2');

-- Cycle préparatoire : CP1, CP2
INSERT INTO classes (nom_classe, niveau, cycle_id, filiere_id)
values
        ('CP1', 1 , 1 , null ) ,
        ('CP2', 2 , 1 , null ) ;

-- Cycle ingénieur : 3 classes par filière (ITIRC1, ITIRC2, ITIRC3, GI1, ...) = 27 classes
INSERT INTO classes (nom_classe, niveau, cycle_id, filiere_id)
SELECT CONCAT(f.code_filiere, n.niveau), n.niveau, cy.id, f.id
FROM filieres f
CROSS JOIN (SELECT 1 AS niveau UNION SELECT 2 UNION SELECT 3) n
CROSS JOIN cycles cy
WHERE cy.nom_cycle = 'Ingenieure';

USE gestion_notes_ensao;
#insertion d'annee
INSERT INTO annees_universitaires
(libelle, date_debut, date_fin, active)
VALUES
('2026/2027', '2026-09-01', '2027-07-31', TRUE);


-- Données de test : 1 admin 10 étudiants par classe sans les notes, et professeurs (à exécuter après gestion_notes_ensa_douniq.sql)
USE gestion_notes_ensao;


INSERT INTO utilisateurs (nom, prenom, email, mot_de_passe, role)
VALUES ('Scolarite', 'Admin', 'admin@ump.ac.ma', 'Admin123', 'admin');

INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES
('Alami', 'Amine', 'amine.alami@ump.ac.ma', 'Amine@01', 'etudiant'),
('Bennani', 'Salma', 'salma.bennani@ump.ac.ma', 'Salma@02', 'etudiant'),
('Chraibi', 'Youssef', 'youssef.chraibi@ump.ac.ma', 'Youssef@03', 'etudiant'),
('Daoudi', 'Imane', 'imane.daoudi@ump.ac.ma', 'Imane@04', 'etudiant'),
('ElFassi', 'Mehdi', 'mehdi.elfassi@ump.ac.ma', 'Mehdi@05', 'etudiant'),
('Ghazi', 'Hajar', 'hajar.ghazi@ump.ac.ma', 'Hajar@06', 'etudiant'),
('Hamidi', 'Anas', 'anas.hamidi@ump.ac.ma', 'Anas@07', 'etudiant'),
('Jabri', 'Khadija', 'khadija.jabri@ump.ac.ma', 'Khadija@08', 'etudiant'),
('Kettani', 'Omar', 'omar.kettani@ump.ac.ma', 'Omar@09', 'etudiant'),
('Lahlou', 'Nada', 'nada.lahlou@ump.ac.ma', 'Nada@10', 'etudiant'),
('Mernissi', 'Amine', 'amine.mernissi@ump.ac.ma', 'Amine@01', 'etudiant'),
('Naciri', 'Salma', 'salma.naciri@ump.ac.ma', 'Salma@02', 'etudiant'),
('Ouazzani', 'Youssef', 'youssef.ouazzani@ump.ac.ma', 'Youssef@03', 'etudiant'),
('Qadiri', 'Imane', 'imane.qadiri@ump.ac.ma', 'Imane@04', 'etudiant'),
('Rahmani', 'Mehdi', 'mehdi.rahmani@ump.ac.ma', 'Mehdi@05', 'etudiant'),
('Sabri', 'Hajar', 'hajar.sabri@ump.ac.ma', 'Hajar@06', 'etudiant'),
('Tahiri', 'Anas', 'anas.tahiri@ump.ac.ma', 'Anas@07', 'etudiant'),
('Wahbi', 'Khadija', 'khadija.wahbi@ump.ac.ma', 'Khadija@08', 'etudiant'),
('Yacoubi', 'Omar', 'omar.yacoubi@ump.ac.ma', 'Omar@09', 'etudiant'),
('Ziani', 'Nada', 'nada.ziani@ump.ac.ma', 'Nada@10', 'etudiant'),
('Amrani', 'Amine', 'amine.amrani@ump.ac.ma', 'Amine@01', 'etudiant'),
('Belkadi', 'Salma', 'salma.belkadi@ump.ac.ma', 'Salma@02', 'etudiant'),
('Cherkaoui', 'Youssef', 'youssef.cherkaoui@ump.ac.ma', 'Youssef@03', 'etudiant'),
('Doukkali', 'Imane', 'imane.doukkali@ump.ac.ma', 'Imane@04', 'etudiant'),
('Ennaji', 'Mehdi', 'mehdi.ennaji@ump.ac.ma', 'Mehdi@05', 'etudiant'),
('Filali', 'Hajar', 'hajar.filali@ump.ac.ma', 'Hajar@06', 'etudiant'),
('Guessous', 'Anas', 'anas.guessous@ump.ac.ma', 'Anas@07', 'etudiant'),
('Hakimi', 'Khadija', 'khadija.hakimi@ump.ac.ma', 'Khadija@08', 'etudiant'),
('Iraqi', 'Omar', 'omar.iraqi@ump.ac.ma', 'Omar@09', 'etudiant'),
('Kabbaj', 'Nada', 'nada.kabbaj@ump.ac.ma', 'Nada@10', 'etudiant'),
('Lamrani', 'Amine', 'amine.lamrani@ump.ac.ma', 'Amine@01', 'etudiant'),
('Moutaouakil', 'Salma', 'salma.moutaouakil@ump.ac.ma', 'Salma@02', 'etudiant'),
('Nejjar', 'Youssef', 'youssef.nejjar@ump.ac.ma', 'Youssef@03', 'etudiant'),
('Ouardi', 'Imane', 'imane.ouardi@ump.ac.ma', 'Imane@04', 'etudiant'),
('Raissi', 'Mehdi', 'mehdi.raissi@ump.ac.ma', 'Mehdi@05', 'etudiant'),
('Slaoui', 'Hajar', 'hajar.slaoui@ump.ac.ma', 'Hajar@06', 'etudiant'),
('Tounsi', 'Anas', 'anas.tounsi@ump.ac.ma', 'Anas@07', 'etudiant'),
('Zeroual', 'Khadija', 'khadija.zeroual@ump.ac.ma', 'Khadija@08', 'etudiant'),
('Bouazza', 'Omar', 'omar.bouazza@ump.ac.ma', 'Omar@09', 'etudiant'),
('Sefrioui', 'Nada', 'nada.sefrioui@ump.ac.ma', 'Nada@10', 'etudiant');

INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT001', 'T00000001', '2004-01-15', id FROM utilisateurs WHERE email = 'amine.alami@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000001';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT002', 'T00000002', '2004-02-15', id FROM utilisateurs WHERE email = 'salma.bennani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000002';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT003', 'T00000003', '2004-03-15', id FROM utilisateurs WHERE email = 'youssef.chraibi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000003';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT004', 'T00000004', '2004-04-15', id FROM utilisateurs WHERE email = 'imane.daoudi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000004';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT005', 'T00000005', '2004-05-15', id FROM utilisateurs WHERE email = 'mehdi.elfassi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000005';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT006', 'T00000006', '2004-06-15', id FROM utilisateurs WHERE email = 'hajar.ghazi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000006';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT007', 'T00000007', '2004-07-15', id FROM utilisateurs WHERE email = 'anas.hamidi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000007';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT008', 'T00000008', '2004-08-15', id FROM utilisateurs WHERE email = 'khadija.jabri@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000008';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT009', 'T00000009', '2004-09-15', id FROM utilisateurs WHERE email = 'omar.kettani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000009';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT010', 'T00000010', '2004-10-15', id FROM utilisateurs WHERE email = 'nada.lahlou@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'ITIRC1' WHERE e.cne = 'T00000010';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT011', 'T00000011', '2004-01-15', id FROM utilisateurs WHERE email = 'amine.mernissi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000011';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT012', 'T00000012', '2004-02-15', id FROM utilisateurs WHERE email = 'salma.naciri@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000012';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT013', 'T00000013', '2004-03-15', id FROM utilisateurs WHERE email = 'youssef.ouazzani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000013';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT014', 'T00000014', '2004-04-15', id FROM utilisateurs WHERE email = 'imane.qadiri@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000014';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT015', 'T00000015', '2004-05-15', id FROM utilisateurs WHERE email = 'mehdi.rahmani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000015';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT016', 'T00000016', '2004-06-15', id FROM utilisateurs WHERE email = 'hajar.sabri@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000016';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT017', 'T00000017', '2004-07-15', id FROM utilisateurs WHERE email = 'anas.tahiri@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000017';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT018', 'T00000018', '2004-08-15', id FROM utilisateurs WHERE email = 'khadija.wahbi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000018';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT019', 'T00000019', '2004-09-15', id FROM utilisateurs WHERE email = 'omar.yacoubi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000019';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT020', 'T00000020', '2004-10-15', id FROM utilisateurs WHERE email = 'nada.ziani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GI1' WHERE e.cne = 'T00000020';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT021', 'T00000021', '2004-01-15', id FROM utilisateurs WHERE email = 'amine.amrani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000021';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT022', 'T00000022', '2004-02-15', id FROM utilisateurs WHERE email = 'salma.belkadi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000022';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT023', 'T00000023', '2004-03-15', id FROM utilisateurs WHERE email = 'youssef.cherkaoui@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000023';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT024', 'T00000024', '2004-04-15', id FROM utilisateurs WHERE email = 'imane.doukkali@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000024';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT025', 'T00000025', '2004-05-15', id FROM utilisateurs WHERE email = 'mehdi.ennaji@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000025';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT026', 'T00000026', '2004-06-15', id FROM utilisateurs WHERE email = 'hajar.filali@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000026';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT027', 'T00000027', '2004-07-15', id FROM utilisateurs WHERE email = 'anas.guessous@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000027';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT028', 'T00000028', '2004-08-15', id FROM utilisateurs WHERE email = 'khadija.hakimi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000028';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT029', 'T00000029', '2004-09-15', id FROM utilisateurs WHERE email = 'omar.iraqi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000029';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT030', 'T00000030', '2004-10-15', id FROM utilisateurs WHERE email = 'nada.kabbaj@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'GC1' WHERE e.cne = 'T00000030';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT031', 'T00000031', '2005-01-15', id FROM utilisateurs WHERE email = 'amine.lamrani@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000031';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT032', 'T00000032', '2005-02-15', id FROM utilisateurs WHERE email = 'salma.moutaouakil@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000032';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT033', 'T00000033', '2005-03-15', id FROM utilisateurs WHERE email = 'youssef.nejjar@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000033';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT034', 'T00000034', '2005-04-15', id FROM utilisateurs WHERE email = 'imane.ouardi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000034';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT035', 'T00000035', '2005-05-15', id FROM utilisateurs WHERE email = 'mehdi.raissi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000035';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT036', 'T00000036', '2005-06-15', id FROM utilisateurs WHERE email = 'hajar.slaoui@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000036';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT037', 'T00000037', '2005-07-15', id FROM utilisateurs WHERE email = 'anas.tounsi@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000037';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT038', 'T00000038', '2005-08-15', id FROM utilisateurs WHERE email = 'khadija.zeroual@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000038';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT039', 'T00000039', '2005-09-15', id FROM utilisateurs WHERE email = 'omar.bouazza@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000039';
INSERT IGNORE INTO etudiants (code_apogee, cne, date_naissance, user_id)
  SELECT 'APT040', 'T00000040', '2005-10-15', id FROM utilisateurs WHERE email = 'nada.sefrioui@ump.ac.ma';
INSERT IGNORE INTO inscriptions (etudiant_id, classe_id, annee_universitaire, date_inscription)
  SELECT e.id, c.id, '2026/2027', '2026-09-01' FROM etudiants e JOIN classes c ON c.nom_classe = 'CP1' WHERE e.cne = 'T00000040';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GI101', 'Algorithmique', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GI1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GI102', 'Architecture des ordinateurs', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GI1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GC101', 'Résistance des matériaux', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GC1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GC102', 'Topographie', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GC1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'CP102', 'Algèbre 1', 0.3, 0, 0.7, id, 1 FROM classes WHERE nom_classe = 'CP1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'CP103', 'Physique 1', 0.3, 0, 0.7, id, 1 FROM classes WHERE nom_classe = 'CP1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GI103', 'Base de données', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GI1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GI104', 'Programmation C', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GI1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GI105', 'Analyse numérique', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GI1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GC103', 'Mécanique des sols', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GC1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GC104', 'Dessin technique', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GC1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'GC105', 'Matériaux de construction', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'GC1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'CP104', 'Chimie 1', 0.3, 0, 0.7, id, 1 FROM classes WHERE nom_classe = 'CP1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'CP105', 'Informatique 1', 0.3, 0, 0.7, id, 1 FROM classes WHERE nom_classe = 'CP1';

-- Professeurs
INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES ('Berrahou', 'Nadia', 'nadia.berrahou@ump.ac.ma', 'Nadia@123', 'professeur');
INSERT IGNORE INTO professeurs (departement, user_id)
  SELECT 'Mathématiques', id FROM utilisateurs WHERE email = 'nadia.berrahou@ump.ac.ma';
INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES ('Ouali', 'Hicham', 'hicham.ouali@ump.ac.ma', 'Hicham@123', 'professeur');
INSERT IGNORE INTO professeurs (departement, user_id)
  SELECT 'Informatique', id FROM utilisateurs WHERE email = 'hicham.ouali@ump.ac.ma';
INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES ('Zerouali', 'Samir', 'samir.zerouali@ump.ac.ma', 'Samir@123', 'professeur');
INSERT IGNORE INTO professeurs (departement, user_id)
  SELECT 'Génie Civil', id FROM utilisateurs WHERE email = 'samir.zerouali@ump.ac.ma';
INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES ('Fassi', 'Leila', 'leila.fassi@ump.ac.ma', 'Leila@123', 'professeur');
INSERT IGNORE INTO professeurs (departement, user_id)
  SELECT 'Génie Civil', id FROM utilisateurs WHERE email = 'leila.fassi@ump.ac.ma';
INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES ('Haddou', 'Rachid', 'rachid.haddou@ump.ac.ma', 'Rachid@123', 'professeur');
INSERT IGNORE INTO professeurs (departement, user_id)
  SELECT 'Physique-Chimie', id FROM utilisateurs WHERE email = 'rachid.haddou@ump.ac.ma';

INSERT IGNORE INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES ('Mansouri', 'Karim', 'k.mansouri@ump.ac.ma', 'Karim@123', 'professeur');
INSERT IGNORE INTO professeurs (departement, user_id)
  SELECT 'Informatique', id FROM utilisateurs WHERE email = 'k.mansouri@ump.ac.ma';

-- Modules manquants
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'CP101', 'Analyse 1', 0.3, 0, 0.7, id, 1 FROM classes WHERE nom_classe = 'CP1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'ITIRC101', 'Réseaux informatiques', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'ITIRC1';
INSERT IGNORE INTO modules (code_module, intitule, coef_cc, coef_tp, coef_exam, classe_id, semestre_id)
  SELECT 'ITIRC102', 'Systèmes d''exploitation', 0.2, 0.2, 0.6, id, 1 FROM classes WHERE nom_classe = 'ITIRC1';

-- Affectations (un professeur peut enseigner dans plusieurs classes)
INSERT IGNORE INTO affectations (professeur_id, module_id, annee_universitaire)
  SELECT p.id, m.id, '2026/2027' FROM professeurs p JOIN utilisateurs u ON u.id = p.user_id, modules m
  WHERE u.email = 'nadia.berrahou@ump.ac.ma' AND m.code_module IN ('CP101', 'CP102', 'GI105');
INSERT IGNORE INTO affectations (professeur_id, module_id, annee_universitaire)
  SELECT p.id, m.id, '2026/2027' FROM professeurs p JOIN utilisateurs u ON u.id = p.user_id, modules m
  WHERE u.email = 'hicham.ouali@ump.ac.ma' AND m.code_module IN ('GI101', 'GI103', 'GI104', 'CP105');
INSERT IGNORE INTO affectations (professeur_id, module_id, annee_universitaire)
  SELECT p.id, m.id, '2026/2027' FROM professeurs p JOIN utilisateurs u ON u.id = p.user_id, modules m
  WHERE u.email = 'samir.zerouali@ump.ac.ma' AND m.code_module IN ('GC101', 'GC103', 'GC105');
INSERT IGNORE INTO affectations (professeur_id, module_id, annee_universitaire)
  SELECT p.id, m.id, '2026/2027' FROM professeurs p JOIN utilisateurs u ON u.id = p.user_id, modules m
  WHERE u.email = 'leila.fassi@ump.ac.ma' AND m.code_module IN ('GC102', 'GC104');
INSERT IGNORE INTO affectations (professeur_id, module_id, annee_universitaire)
  SELECT p.id, m.id, '2026/2027' FROM professeurs p JOIN utilisateurs u ON u.id = p.user_id, modules m
  WHERE u.email = 'rachid.haddou@ump.ac.ma' AND m.code_module IN ('CP103', 'CP104');
INSERT IGNORE INTO affectations (professeur_id, module_id, annee_universitaire)
  SELECT p.id, m.id, '2026/2027' FROM professeurs p JOIN utilisateurs u ON u.id = p.user_id, modules m
  WHERE u.email = 'k.mansouri@ump.ac.ma' AND m.code_module IN ('GI102', 'ITIRC101', 'ITIRC102');