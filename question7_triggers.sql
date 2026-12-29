USE gestion_notes_ensao;

DROP TRIGGER IF EXISTS trg_notes_before_insert;
DROP TRIGGER IF EXISTS trg_notes_before_update;

DELIMITER //

CREATE TRIGGER trg_notes_before_insert
BEFORE INSERT ON notes
FOR EACH ROW
BEGIN
    IF (NEW.note_cc IS NOT NULL AND (NEW.note_cc < 0 OR NEW.note_cc > 20))
    OR (NEW.note_tp IS NOT NULL AND (NEW.note_tp < 0 OR NEW.note_tp > 20))
    OR (NEW.note_exam IS NOT NULL AND (NEW.note_exam < 0 OR NEW.note_exam > 20))
    OR (NEW.note_rattrapage IS NOT NULL AND (NEW.note_rattrapage < 0 OR NEW.note_rattrapage > 20)) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erreur ENSAO : La note doit être comprise entre 0 et 20.';
    END IF;

END //

CREATE TRIGGER trg_notes_before_update
BEFORE UPDATE ON notes
FOR EACH ROW
BEGIN
    IF OLD.verrouille = TRUE AND NEW.verrouille = TRUE THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Note verrouillée : modification interdite après validation du jury.';
    END IF;

    IF (NEW.note_cc IS NOT NULL AND (NEW.note_cc < 0 OR NEW.note_cc > 20))
    OR (NEW.note_tp IS NOT NULL AND (NEW.note_tp < 0 OR NEW.note_tp > 20))
    OR (NEW.note_exam IS NOT NULL AND (NEW.note_exam < 0 OR NEW.note_exam > 20))
    OR (NEW.note_rattrapage IS NOT NULL AND (NEW.note_rattrapage < 0 OR NEW.note_rattrapage > 20)) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erreur ENSAO : La note doit être comprise entre 0 et 20.';
    END IF;

END //

DELIMITER ;
