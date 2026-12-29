USE gestion_notes_ensao;

DROP PROCEDURE IF EXISTS sp_authentifier;

DELIMITER //

CREATE PROCEDURE sp_authentifier(
    IN p_email VARCHAR(100),
    IN p_mdp   VARCHAR(255)
)
SQL SECURITY DEFINER
BEGIN
    SELECT
        u.id,
        u.nom,
        u.prenom,
        u.email,
        u.login_cne,
        u.role,
        e.cne,
        p.id AS professeur_id
    FROM utilisateurs u
    LEFT JOIN etudiants e ON e.user_id = u.id
    LEFT JOIN professeurs p ON p.user_id = u.id
    WHERE u.email = p_email
      AND BINARY u.mot_de_passe = BINARY p_mdp
    LIMIT 1;

END //

DELIMITER ;

CREATE USER IF NOT EXISTS 'auth_ensao'@'localhost' IDENTIFIED BY 'auth_ensao';
GRANT EXECUTE ON PROCEDURE gestion_notes_ensao.sp_authentifier TO 'auth_ensao'@'localhost';
FLUSH PRIVILEGES;
