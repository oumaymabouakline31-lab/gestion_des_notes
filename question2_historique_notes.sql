USE gestion_notes_ensao;

CREATE TABLE IF NOT EXISTS historique_notes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    note_id INT NOT NULL,
    champ_modifie VARCHAR(30) NOT NULL,
    ancienne_note DECIMAL(4,2) NULL,
    nouvelle_note DECIMAL(4,2) NULL,
    modifie_par VARCHAR(100) NOT NULL,
    date_modification DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_historique_note FOREIGN KEY (note_id)
        REFERENCES notes(id)
        ON DELETE RESTRICT
) ENGINE=InnoDB;
