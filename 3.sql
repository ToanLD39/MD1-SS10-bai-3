CREATE TABLE employees_log (
    log_id SERIAL PRIMARY KEY,
    employee_id INT,
    operation VARCHAR(10),
    old_data JSONB,
    new_data JSONB,
    change_time TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_employee_changes()
RETURNS TRIGGER AS $$
BEGIN
    -- Ghi lại thông tin vào bảng employees_log
    INSERT INTO employees_log (employee_id, operation, old_data, new_data, change_time)
    VALUES (
        COALESCE(OLD.id, NEW.id),
        CASE 
            WHEN TG_OP = 'INSERT' THEN 'INSERT'
            WHEN TG_OP = 'UPDATE' THEN 'UPDATE'
            WHEN TG_OP = 'DELETE' THEN 'DELETE'
        END,
        CASE WHEN TG_OP = 'UPDATE' OR TG_OP = 'DELETE' THEN row_to_json(OLD) ELSE NULL END,
        CASE WHEN TG_OP = 'UPDATE' OR TG_OP = 'INSERT' THEN row_to_json(NEW) ELSE NULL END,
        NOW()
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_log_employees_changes
    AFTER INSERT OR UPDATE OR DELETE ON employees
    FOR EACH ROW
    EXECUTE FUNCTION log_employee_changes();

-- Tạo bảng employees
CREATE TABLE employees (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    position VARCHAR(50),
    salary NUMERIC
);

-- Chèn dữ liệu mẫu
INSERT INTO employees (name, position, salary) VALUES
('Nguyễn Văn A', 'Developer', 10000000.00),
('Trần Thị B', 'Manager', 15000000.00);

-- Cập nhật dữ liệu
UPDATE employees SET salary = 12000000.00 WHERE name = 'Nguyễn Văn A';

-- Xóa dữ liệu
DELETE FROM employees WHERE name = 'Trần Thị B';

-- Kiểm tra kết quả trong bảng employees_log
SELECT * FROM employees_log;

