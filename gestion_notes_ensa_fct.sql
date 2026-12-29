USE gestion_notes_ensao;
DROP FUNCTION IF EXISTS fn_calculer_moyenne;
DROP FUNCTION IF EXISTS fn_statut_note;

DELIMITER //

CREATE FUNCTION fn_calculer_moyenne(
    p_note_cc   DECIMAL(4,2),
    p_note_tp   DECIMAL(4,2),
    p_note_exam DECIMAL(4,2),
    p_coef_cc   DECIMAL(4,2),
    p_coef_tp   DECIMAL(4,2),
    p_coef_exam DECIMAL(4,2)
)
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN
    DECLARE v_total_coef DECIMAL(6,2);

    SET v_total_coef = COALESCE(p_coef_cc, 0) + COALESCE(p_coef_tp, 0) + COALESCE(p_coef_exam, 0);

    IF v_total_coef = 0 THEN
        RETURN NULL;
    END IF;

    -- Une composante n'est exigée que si son coefficient est > 0
    -- (module sans TP : coef_tp = 0, la note TP peut rester NULL).
    -- Si une composante utilisée n'est pas encore saisie -> moyenne NULL (pas calculable).
    IF (COALESCE(p_coef_cc, 0)   > 0 AND p_note_cc   IS NULL)
    OR (COALESCE(p_coef_tp, 0)   > 0 AND p_note_tp   IS NULL)
    OR (COALESCE(p_coef_exam, 0) > 0 AND p_note_exam IS NULL) THEN
        RETURN NULL;
    END IF;

    RETURN ROUND(
        (
            COALESCE(p_note_cc, 0)   * COALESCE(p_coef_cc, 0) +
            COALESCE(p_note_tp, 0)   * COALESCE(p_coef_tp, 0) +
            COALESCE(p_note_exam, 0) * COALESCE(p_coef_exam, 0)
        ) / v_total_coef,
        2
    );
END //

-- V : validé ; RAT : rattrapage ; COMP : à compenser (admin) ; RED : redouble
CREATE FUNCTION fn_statut_note(
    p_moyenne   DECIMAL(5,2),
    p_session   VARCHAR(15),
    p_nom_cycle VARCHAR(20)
)
RETURNS VARCHAR(4)
DETERMINISTIC
BEGIN
    DECLARE v_seuil, v_min DECIMAL(4,2);

    IF p_moyenne IS NULL THEN
        RETURN NULL;
    END IF;

    IF p_nom_cycle = 'Preparatoire' THEN
        SET v_seuil = 10, v_min = 7;
    ELSE
        SET v_seuil = 12, v_min = 8;
    END IF;

    IF p_moyenne >= v_seuil THEN
        RETURN 'V';
    ELSEIF p_session = 'Normale' THEN
        RETURN 'RAT';
    ELSEIF p_moyenne >= v_min THEN
        RETURN 'COMP';
    END IF;

    RETURN 'RED';
END //

DELIMITER ;