CREATE DATABASE IF NOT EXISTS gestion_notes_ensao CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gestion_notes_ensao;

CREATE TABLE IF NOT EXISTS utilisateurs (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    nom           VARCHAR(50)  NOT NULL,
    prenom        VARCHAR(50)  NOT NULL,
    email         VARCHAR(100) NOT NULL UNIQUE,
    mot_de_passe  VARCHAR(255) NOT NULL,
    role          ENUM('admin','professeur','etudiant') NOT NULL,
    CONSTRAINT chk_email_ump CHECK (email LIKE '%@ump.ac.ma')
) ENGINE=InnoDB;

-- Cycles : le seuil de validation (10 prépa / 12 ingénieur) 
CREATE TABLE IF NOT EXISTS cycles (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    nom_cycle  ENUM('Preparatoire','Ingenieure') NOT NULL UNIQUE
) ENGINE=InnoDB;

-- Filières du cycle ingénieur 
CREATE TABLE IF NOT EXISTS filieres (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    code_filiere VARCHAR(10)  NOT NULL UNIQUE,
    nom_filiere  VARCHAR(100) NOT NULL
) ENGINE=InnoDB;


CREATE TABLE IF NOT EXISTS classes (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    nom_classe  VARCHAR(20) NOT NULL UNIQUE,
    niveau      INT     NOT NULL,
    cycle_id    INT         NOT NULL,
    filiere_id  INT         NULL,
    FOREIGN KEY (cycle_id)   REFERENCES cycles(id)   ON DELETE RESTRICT,
    FOREIGN KEY (filiere_id) REFERENCES filieres(id) ON DELETE RESTRICT,
    CONSTRAINT chk_niveau CHECK (niveau BETWEEN 1 AND 3)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS annees_universitaires (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    libelle     VARCHAR(9) NOT NULL UNIQUE,          
    date_debut  DATE NULL,
    date_fin    DATE NULL,
    active      BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT chk_annee_format CHECK (libelle LIKE '____/____')
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS semestres (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    code_semestre VARCHAR(5)  NOT NULL UNIQUE,
    libelle       VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS modules (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    code_module VARCHAR(15)  NOT NULL UNIQUE,
    intitule    VARCHAR(100) NOT NULL,
    coef_cc     DECIMAL(3,2) NOT NULL DEFAULT 0.20,
    coef_tp     DECIMAL(3,2) NOT NULL DEFAULT 0.20,
    coef_exam   DECIMAL(3,2) NOT NULL DEFAULT 0.60,
    classe_id   INT NOT NULL,
    semestre_id INT NOT NULL,
    FOREIGN KEY (classe_id)   REFERENCES classes(id)   ON DELETE RESTRICT,
    FOREIGN KEY (semestre_id) REFERENCES semestres(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS etudiants (
    id             INT AUTO_INCREMENT PRIMARY KEY,
    code_apogee    VARCHAR(15) NOT NULL UNIQUE,
    cne            VARCHAR(15) NOT NULL UNIQUE,
    date_naissance DATE        NOT NULL,
    user_id        INT NOT NULL UNIQUE,
    FOREIGN KEY (user_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Historique : dans quelle classe était l'étudiant à chaque année (une classe par année)
-- RESTRICT : on ne supprime jamais l'historique par accident
CREATE TABLE IF NOT EXISTS inscriptions (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    etudiant_id         INT        NOT NULL,
    classe_id           INT        NOT NULL,
    annee_universitaire VARCHAR(9) NOT NULL,
    date_inscription    DATE NULL,
    UNIQUE KEY uq_inscription (etudiant_id, annee_universitaire),
    FOREIGN KEY (etudiant_id)         REFERENCES etudiants(id)                   ON DELETE RESTRICT,
    FOREIGN KEY (classe_id)           REFERENCES classes(id)                     ON DELETE RESTRICT,
    FOREIGN KEY (annee_universitaire) REFERENCES annees_universitaires(libelle)  ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS professeurs (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    departement VARCHAR(100) NOT NULL,
    user_id     INT NOT NULL UNIQUE,
    FOREIGN KEY (user_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS affectations (
    id                  INT AUTO_INCREMENT PRIMARY KEY,
    professeur_id       INT NOT NULL,
    module_id           INT NOT NULL,
    annee_universitaire VARCHAR(9) NOT NULL,
    UNIQUE KEY affectation (professeur_id, module_id, annee_universitaire),
    FOREIGN KEY (professeur_id)       REFERENCES professeurs(id)                 ON DELETE CASCADE,
    FOREIGN KEY (module_id)           REFERENCES modules(id)                     ON DELETE CASCADE,
    FOREIGN KEY (annee_universitaire) REFERENCES annees_universitaires(libelle)  ON DELETE RESTRICT
) ENGINE=InnoDB;