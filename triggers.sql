--
-- Autor: David Ruiz
-- Fecha: Octubre de 2026
-- Descripción: Triggers de employees_db
-- Se incluye en: iissi1/teoria/t11 y iissi1/ejercicios/req2sql/5_Empleados
--

-- #region t_biu_employees_rn04_self_boss
DELIMITER //
CREATE OR REPLACE TRIGGER t_biu_employees_rn04_self_boss
BEFORE INSERT OR UPDATE ON employees
FOR EACH ROW
BEGIN
	IF NEW.employee_id = NEW.boss_id THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'RN04: Un empleado no puede ser su propio jefe';
	END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER t_ai_employees_rn04_self_boss
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
	IF NEW.employee_id = NEW.boss_id THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'RN04: Un empleado no puede ser su propio jefe';
	END IF;
END //
DELIMITER ;
-- #endregion


DELIMITER //
CREATE OR REPLACE TRIGGER t_bu_employees_rn06_fee_change
BEFORE UPDATE ON employees
FOR EACH ROW
BEGIN
	IF ABS(NEW.fee - OLD.fee) > 0.2 THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'RN06: La diferencia absoluta de comisión no puede superar 0.2';
	END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER t_biu_employees_rn02_max_employees
BEFORE INSERT OR UPDATE ON employees
FOR EACH ROW
BEGIN
	DECLARE v_employee_count INT DEFAULT 0;

	
		IF NOT (NEW.department_id <=> OLD.department_id) THEN
		SELECT COUNT(*) INTO v_employee_count
		FROM employees e
		WHERE e.department_id = NEW.department_id;

		IF v_employee_count >= 5 THEN
			SIGNAL SQLSTATE '45000'
				SET MESSAGE_TEXT = 'RN02: Un departamento no puede tener más de cinco empleados';
		END IF;
	END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER t_bi_employees_ri02_default_start_date
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
	IF NEW.start_date IS NULL THEN
		SET NEW.start_date = CURDATE();
	END IF;
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE TRIGGER t_biu_employees_ra03_salary_range
BEFORE INSERT OR UPDATE ON employees
FOR EACH ROW
BEGIN
	DECLARE v_min_salary DOUBLE;
	DECLARE v_max_salary DOUBLE;

	SELECT c.min_salary, c.max_salary
	INTO v_min_salary, v_max_salary
	FROM categories c
	WHERE c.category_id = NEW.category_id;

	IF NEW.salary < v_min_salary OR NEW.salary > v_max_salary THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'RA03: El salario del empleado debe estar entre el mínimo y el máximo de su categoría';
	END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER t_bu_categories_ra03_salary_range
BEFORE UPDATE ON categories
FOR EACH ROW
BEGIN
	IF EXISTS (
		SELECT *
		FROM employees e
		WHERE e.category_id = OLD.category_id
			AND (e.salary < NEW.min_salary OR e.salary > NEW.max_salary)
	) THEN
		SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'RA03: Hay empleados en esta categoría con salario fuera del nuevo rango';
	END IF;
END //
DELIMITER ;
