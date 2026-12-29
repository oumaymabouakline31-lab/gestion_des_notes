USE gestion_notes_ensao;

CREATE TABLE IF NOT EXISTS notes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    etudiant_id INT NOT NULL,
    module_id INT NOT NULL,
    annee_universitaire VARCHAR(9) NOT NULL,
    note_cc DECIMAL(4,2) NULL,
    note_tp DECIMAL(4,2) NULL,
    note_exam DECIMAL(4,2) NULL,
    note_rattrapage DECIMAL(4,2) NULL,
    moyenne_finale DECIMAL(4,2) NULL,
    statut ENUM('V', 'RAT', 'RED', 'COMP', 'NV') NULL,
    session ENUM('Normale', 'Rattrapage') NOT NULL DEFAULT 'Normale',
    verrouille BOOLEAN NOT NULL DEFAULT FALSE,

    CONSTRAINT fk_notes_etudiant FOREIGN KEY (etudiant_id) REFERENCES etudiants (id) ON DELETE RESTRICT,
    CONSTRAINT fk_notes_module FOREIGN KEY (module_id) REFERENCES modules (id) ON DELETE RESTRICT,
    CONSTRAINT uq_notes_etudiant_module_annee UNIQUE (etudiant_id, module_id, annee_universitaire),
    CONSTRAINT chk_notes_cc CHECK (note_cc IS NULL OR note_cc BETWEEN 0 AND 20),
    CONSTRAINT chk_notes_tp CHECK (note_tp IS NULL OR note_tp BETWEEN 0 AND 20),
    CONSTRAINT chk_notes_exam CHECK (note_exam IS NULL OR note_exam BETWEEN 0 AND 20),
    CONSTRAINT chk_notes_rattrapage CHECK (note_rattrapage IS NULL OR note_rattrapage BETWEEN 0 AND 20),
    CONSTRAINT chk_notes_moyenne CHECK (moyenne_finale IS NULL OR moyenne_finale BETWEEN 0 AND 20)
) ENGINE=InnoDB;
