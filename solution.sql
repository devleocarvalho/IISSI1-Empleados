USE employees_db;

DELIMITER //
CREATE OR REPLACE PROCEDURE p_end_contract(
	p_employee_id INT,
	p_end_date DATE
)
BEGIN
	DECLARE v_employee ROW TYPE OF employees;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
	BEGIN
		ROLLBACK;
		RESIGNAL;
	END;

	IF p_end_date IS NULL THEN
		SET p_end_date = CURDATE();
	END IF;

	START TRANSACTION;

	SELECT * INTO v_employee
	FROM employees e
	WHERE e.employee_id = p_employee_id;

	IF v_employee.employee_id IS NULL THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El empleado no existe';
	END IF;

	IF v_employee.end_date IS NOT NULL THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'El empleado ya ha terminado su contrato';
	END IF;
	UPDATE employees
	SET boss_id = v_employee.boss_id
	WHERE boss_id = p_employee_id
		AND end_date IS NULL;

	UPDATE employees
	SET end_date = p_end_date
	WHERE employee_id = p_employee_id;

	COMMIT;
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE FUNCTION f_num_subordinates(p_employee_id INT) RETURNS INT
BEGIN
	RETURN (
		SELECT COUNT(*)
		FROM employees e
		WHERE e.boss_id = p_employee_id
			AND e.end_date IS NULL
	);
END //
DELIMITER ;
