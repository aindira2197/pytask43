CREATE TABLE Thread_Pool (
    id INT PRIMARY KEY,
    task_name VARCHAR(255),
    task_status VARCHAR(255),
    thread_id INT,
    start_time TIMESTAMP,
    end_time TIMESTAMP
);

CREATE TABLE Threads (
    id INT PRIMARY KEY,
    thread_name VARCHAR(255),
    thread_status VARCHAR(255),
    max_tasks INT
);

CREATE TABLE Tasks (
    id INT PRIMARY KEY,
    task_name VARCHAR(255),
    task_status VARCHAR(255),
    thread_id INT,
    start_time TIMESTAMP,
    end_time TIMESTAMP
);

INSERT INTO Threads (id, thread_name, thread_status, max_tasks) 
VALUES (1, 'Thread-1', 'active', 5),
       (2, 'Thread-2', 'active', 5),
       (3, 'Thread-3', 'active', 5);

INSERT INTO Tasks (id, task_name, task_status, thread_id, start_time, end_time) 
VALUES (1, 'Task-1', 'pending', 1, NULL, NULL),
       (2, 'Task-2', 'pending', 1, NULL, NULL),
       (3, 'Task-3', 'pending', 2, NULL, NULL),
       (4, 'Task-4', 'pending', 2, NULL, NULL),
       (5, 'Task-5', 'pending', 3, NULL, NULL);

CREATE PROCEDURE assign_task_to_thread()
BEGIN
    DECLARE task_id INT;
    DECLARE thread_id INT;
    SET task_id = (SELECT id FROM Tasks WHERE task_status = 'pending' LIMIT 1);
    SET thread_id = (SELECT id FROM Threads WHERE thread_status = 'active' ORDER BY max_tasks ASC LIMIT 1);
    UPDATE Tasks SET thread_id = thread_id, task_status = 'in_progress' WHERE id = task_id;
    UPDATE Thread_Pool SET task_name = (SELECT task_name FROM Tasks WHERE id = task_id), task_status = 'in_progress', thread_id = thread_id, start_time = NOW();
END;

CREATE PROCEDURE complete_task()
BEGIN
    DECLARE task_id INT;
    SET task_id = (SELECT id FROM Tasks WHERE task_status = 'in_progress' LIMIT 1);
    UPDATE Tasks SET task_status = 'completed', end_time = NOW() WHERE id = task_id;
    UPDATE Thread_Pool SET task_status = 'completed', end_time = NOW() WHERE task_name = (SELECT task_name FROM Tasks WHERE id = task_id);
END;

CREATE TRIGGER assign_task_after_insert AFTER INSERT ON Tasks
FOR EACH ROW
CALL assign_task_to_thread();

CREATE TRIGGER complete_task_after_update AFTER UPDATE ON Tasks
FOR EACH ROW
CALL complete_task();

INSERT INTO Tasks (id, task_name, task_status, thread_id, start_time, end_time) 
VALUES (6, 'Task-6', 'pending', NULL, NULL, NULL);

UPDATE Tasks SET task_status = 'completed' WHERE id = 1;

SELECT * FROM Thread_Pool;
SELECT * FROM Tasks;