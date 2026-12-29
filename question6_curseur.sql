USE gestion_notes_ensao;

DROP PROCEDURE IF EXISTS sp_deliberation_semestre;

DELIMITER //

CREATE PROCEDURE sp_deliberation_semestre(
    IN p_semestre_id INT,
    IN p_annee VARCHAR(9)
)
BEGIN
    DECLARE v_note_id INT;
    DECLARE v_cc DECIMAL(4,2);
    DECLARE v_tp DECIMAL(4,2);
    DECLARE v_exam DECIMAL(4,2);
    DECLARE v_rat DECIMAL(4,2);
    DECLARE v_session VARCHAR(15);
    DECLARE v_coef_cc DECIMAL(4,2);
    DECLARE v_coef_tp DECIMAL(4,2);
    DECLARE v_coef_exam DECIMAL(4,2);
    DECLARE v_nom_cycle VARCHAR(20);

    DECLARE v_note_exam_retenue DECIMAL(4,2);
    DECLARE v_moyenne DECIMAL(4,2);
    DECLARE v_statut VARCHAR(4);
    DECLARE fini INT DEFAULT 0;

    DECLARE etud_cursor CURSOR FOR
        SELECT
            n.id,
            n.note_cc,
            n.note_tp,
            n.note_exam,
            n.note_rattrapage,
            n.session,
            m.coef_cc,
            m.coef_tp,
            m.coef_exam,
            cy.nom_cycle
        FROM notes n
        INNER JOIN modules m ON n.module_id = m.id
        INNER JOIN classes c ON m.classe_id = c.id
        INNER JOIN cycles cy ON c.cycle_id = cy.id
        WHERE m.semestre_id = p_semestre_id
          AND n.annee_universitaire = p_annee
          AND n.verrouille = FALSE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET fini = 1;

    OPEN etud_cursor;

    boucle_notes: LOOP
        FETCH etud_cursor INTO
            v_note_id, v_cc, v_tp, v_exam, v_rat, v_session,
            v_coef_cc, v_coef_tp, v_coef_exam, v_nom_cycle;

        IF fini = 1 THEN
            LEAVE boucle_notes;
        END IF;

        IF v_session = 'Rattrapage' AND v_rat IS NOT NULL THEN
            SET v_note_exam_retenue = GREATEST(COALESCE(v_exam, 0), v_rat);
        ELSE
            SET v_note_exam_retenue = v_exam;
        END IF;

        SET v_moyenne = fn_calculer_moyenne(
            v_cc, v_tp, v_note_exam_retenue,
            v_coef_cc, v_coef_tp, v_coef_exam
        );
        SET v_statut = fn_statut_note(v_moyenne, v_session, v_nom_cycle);

        UPDATE notes
        SET moyenne_finale = v_moyenne,
            statut = v_statut
        WHERE id = v_note_id;

    END LOOP boucle_notes;

    CLOSE etud_cursor;

END //

DELIMITER ;
