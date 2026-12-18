-- Online Interview Preparation and Candidate Management System
-- Database: InterviewPrepDB


CREATE DATABASE IF NOT EXISTS InterviewPrepDB;
USE InterviewPrepDB;


-- PHASE 2: RELATIONAL SCHEMA (14 NORMALIZED TABLES)

-- 1. Candidate
CREATE TABLE IF NOT EXISTS Candidate (
    Candidate_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    College VARCHAR(120),
    Graduation_Year SMALLINT,
    Experience_Level ENUM('Fresher','Entry-Level','Intermediate','Experienced') NOT NULL,
    CHECK (Graduation_Year IS NULL OR Graduation_Year BETWEEN 1950 AND 2100)
);

-- 2. Company
CREATE TABLE IF NOT EXISTS Company (
    Company_ID INT AUTO_INCREMENT PRIMARY KEY,
    Company_Name VARCHAR(150) NOT NULL UNIQUE,
    Industry VARCHAR(100),
    Location VARCHAR(150),
    Website VARCHAR(255)
);

-- 3. Job_Role
CREATE TABLE IF NOT EXISTS Job_Role (
    Role_ID INT AUTO_INCREMENT PRIMARY KEY,
    Role_Name VARCHAR(120) NOT NULL,
    Department VARCHAR(100),
    Experience_Level VARCHAR(60),
    Description TEXT
);

-- 4. Topic
CREATE TABLE IF NOT EXISTS Topic (
    Topic_ID INT AUTO_INCREMENT PRIMARY KEY,
    Topic_Name VARCHAR(120) NOT NULL UNIQUE,
    Category VARCHAR(80),
    Difficulty_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL,
    Description TEXT
);

-- 5. Question
CREATE TABLE IF NOT EXISTS Question (
    Question_ID INT AUTO_INCREMENT PRIMARY KEY,
    Question_Text TEXT NOT NULL,
    Question_Type ENUM('MCQ','Coding','Theory','Behavioral','System Design') NOT NULL,
    Difficulty_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL,
    Expected_Time_Minutes SMALLINT,
    Explanation TEXT,
    CHECK (Expected_Time_Minutes IS NULL OR Expected_Time_Minutes > 0)
);

-- 6. Question_Topic (M:N bridge between Question and Topic)
CREATE TABLE IF NOT EXISTS Question_Topic (
    Question_ID INT NOT NULL,
    Topic_ID INT NOT NULL,
    PRIMARY KEY (Question_ID, Topic_ID),
    FOREIGN KEY (Question_ID) REFERENCES Question(Question_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (Topic_ID) REFERENCES Topic(Topic_ID)
        ON UPDATE CASCADE ON DELETE CASCADE
);

-- 7. Practice_Session
CREATE TABLE IF NOT EXISTS Practice_Session (
    Session_ID INT AUTO_INCREMENT PRIMARY KEY,
    Candidate_ID INT NOT NULL,
    Start_Time DATETIME NOT NULL,
    End_Time DATETIME,
    Score DECIMAL(6,2),
    Status ENUM('Started','Completed','Abandoned') NOT NULL DEFAULT 'Started',
    Session_Type VARCHAR(60) NOT NULL,
    FOREIGN KEY (Candidate_ID) REFERENCES Candidate(Candidate_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Score IS NULL OR Score >= 0),
    CHECK (End_Time IS NULL OR End_Time >= Start_Time)
);

-- 8. Interviewer
CREATE TABLE IF NOT EXISTS Interviewer (
    Interviewer_ID INT AUTO_INCREMENT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    Expertise VARCHAR(150),
    Status ENUM('Active','On Leave','Inactive') NOT NULL DEFAULT 'Active'
);

-- 9. Mock_Interview
CREATE TABLE IF NOT EXISTS Mock_Interview (
    Mock_Interview_ID INT AUTO_INCREMENT PRIMARY KEY,
    Candidate_ID INT NOT NULL,
    Interviewer_ID INT NOT NULL,
    Scheduled_Date DATE NOT NULL,
    Scheduled_Time TIME NOT NULL,
    Mode ENUM('Online','In-Person','Phone') NOT NULL,
    Status ENUM('Scheduled','Completed','Cancelled','No-Show') NOT NULL DEFAULT 'Scheduled',
    Overall_Score DECIMAL(5,2),
    FOREIGN KEY (Candidate_ID) REFERENCES Candidate(Candidate_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Interviewer_ID) REFERENCES Interviewer(Interviewer_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Overall_Score IS NULL OR Overall_Score BETWEEN 0 AND 100),
    UNIQUE (Interviewer_ID, Scheduled_Date, Scheduled_Time)
);

-- 10. Assessment
CREATE TABLE IF NOT EXISTS Assessment (
    Assessment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assessment_Name VARCHAR(150) NOT NULL,
    Assessment_Type ENUM('Coding','Technical','Aptitude','Mixed') NOT NULL,
    Duration_Minutes SMALLINT NOT NULL,
    Total_Marks DECIMAL(7,2) NOT NULL,
    Difficulty_Level ENUM('Beginner','Intermediate','Advanced') NOT NULL,
    CHECK (Duration_Minutes > 0),
    CHECK (Total_Marks >= 0)
);

-- 11. Assessment_Question (Dependent bridge entity for Assessment-Question M:N)
CREATE TABLE IF NOT EXISTS Assessment_Question (
    Assessment_Question_ID INT AUTO_INCREMENT PRIMARY KEY,
    Assessment_ID INT NOT NULL,
    Question_ID INT NOT NULL,
    Marks DECIMAL(6,2) NOT NULL,
    Question_Order SMALLINT NOT NULL,
    FOREIGN KEY (Assessment_ID) REFERENCES Assessment(Assessment_ID)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (Question_ID) REFERENCES Question(Question_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    UNIQUE (Assessment_ID, Question_ID),
    UNIQUE (Assessment_ID, Question_Order),
    CHECK (Marks >= 0),
    CHECK (Question_Order > 0)
);

-- 12. Submission
CREATE TABLE IF NOT EXISTS Submission (
    Submission_ID INT AUTO_INCREMENT PRIMARY KEY,
    Candidate_ID INT NOT NULL,
    Assessment_Question_ID INT NOT NULL,
    Submitted_At DATETIME NOT NULL,
    Answer_Text TEXT,
    Code_Text MEDIUMTEXT,
    Score DECIMAL(6,2),
    Result_Status ENUM('Pending','Evaluated','Rejected') NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (Candidate_ID) REFERENCES Candidate(Candidate_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Assessment_Question_ID) REFERENCES Assessment_Question(Assessment_Question_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Score IS NULL OR Score >= 0)
);

-- 13. Feedback
CREATE TABLE IF NOT EXISTS Feedback (
    Feedback_ID INT AUTO_INCREMENT PRIMARY KEY,
    Candidate_ID INT NOT NULL,
    Mock_Interview_ID INT NOT NULL UNIQUE,
    Comments TEXT,
    Technical_Score DECIMAL(5,2),
    Communication_Score DECIMAL(5,2),
    Problem_Solving_Score DECIMAL(5,2),
    Feedback_Date DATE NOT NULL,
    FOREIGN KEY (Candidate_ID) REFERENCES Candidate(Candidate_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Mock_Interview_ID) REFERENCES Mock_Interview(Mock_Interview_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CHECK (Technical_Score IS NULL OR Technical_Score BETWEEN 0 AND 100),
    CHECK (Communication_Score IS NULL OR Communication_Score BETWEEN 0 AND 100),
    CHECK (Problem_Solving_Score IS NULL OR Problem_Solving_Score BETWEEN 0 AND 100)
);

-- 14. Interview_Schedule
CREATE TABLE IF NOT EXISTS Interview_Schedule (
    Schedule_ID INT AUTO_INCREMENT PRIMARY KEY,
    Candidate_ID INT NOT NULL,
    Company_ID INT NOT NULL,
    Role_ID INT NOT NULL,
    Interview_Date DATE NOT NULL,
    Interview_Time TIME NOT NULL,
    Mode ENUM('Online','In-Person','Phone') NOT NULL,
    Status ENUM('Scheduled','Completed','Cancelled','Rescheduled') NOT NULL DEFAULT 'Scheduled',
    Meeting_Link VARCHAR(500),
    FOREIGN KEY (Candidate_ID) REFERENCES Candidate(Candidate_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Company_ID) REFERENCES Company(Company_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    FOREIGN KEY (Role_ID) REFERENCES Job_Role(Role_ID)
        ON UPDATE CASCADE ON DELETE RESTRICT
);


-- PHASE 3: SAMPLE DATA INSERTION (ALL 14 TABLES)


INSERT IGNORE INTO Candidate (
    Candidate_ID, First_Name, Last_Name, Email, Phone, College, Graduation_Year, Experience_Level
) VALUES
    (1, 'Bhavishay', 'Kapoor', 'bhavishay.kapoor@example.com', '+91-9876543210', 'Chitkara University', 2027, 'Fresher'),
    (2, 'Ananya', 'Sharma', 'ananya.sharma@example.com', '+91-9811223344', 'NIT Kurukshetra', 2026, 'Entry-Level'),
    (3, 'Kabir', 'Verma', 'kabir.verma@example.com', '+91-9822334455', 'IIIT Delhi', 2025, 'Intermediate');

INSERT IGNORE INTO Company (
    Company_ID, Company_Name, Industry, Location, Website
) VALUES
    (1, 'TechNova Systems', 'Software & Cloud Services', 'Bengaluru, India', 'https://www.technovasystems.example.com'),
    (2, 'DataPulse Analytics', 'Data Engineering & AI', 'Hyderabad, India', 'https://www.datapulse.example.com'),
    (3, 'FinEdge Technologies', 'FinTech', 'Gurugram, India', 'https://www.finedge.example.com');

INSERT IGNORE INTO Job_Role (
    Role_ID, Role_Name, Department, Experience_Level, Description
) VALUES
    (1, 'Software Development Engineer - I', 'Core Engineering', 'Fresher / Entry-Level', 'Designs, develops, and tests scalable backend and full-stack software services.'),
    (2, 'Data Engineer', 'Data Platform', 'Entry-Level', 'Builds reliable ETL pipelines, relational warehouses, and analytics datasets.'),
    (3, 'Backend Engineer', 'Platform Infrastructure', 'Intermediate', 'Architects high-throughput APIs, distributed caches, and database schemas.');

INSERT IGNORE INTO Topic (
    Topic_ID, Topic_Name, Category, Difficulty_Level, Description
) VALUES
    (1, 'Dynamic Programming & Graphs', 'Algorithms', 'Intermediate', 'Memoization, tabulation, shortest paths, topological sort, and traversal patterns.'),
    (2, 'Relational Database Normalization', 'Databases', 'Beginner', 'Functional dependencies, candidate keys, 1NF, 2NF, 3NF, BCNF, and SQL joins.'),
    (3, 'Distributed Caching & Rate Limiting', 'System Design', 'Advanced', 'Consistent hashing, cache eviction policies, and token-bucket rate limiters.');

INSERT IGNORE INTO Question (
    Question_ID, Question_Text, Question_Type, Difficulty_Level, Expected_Time_Minutes, Explanation
) VALUES
    (1, 'Given a weighted directed graph with non-negative edge weights, find the shortest path from source vertex 0 to all other vertices.', 'Coding', 'Intermediate', 35, 'Use Dijkstra''s algorithm with a min-priority queue for O((V + E) log V) time complexity.'),
    (2, 'Explain the difference between Third Normal Form (3NF) and Boyce-Codd Normal Form (BCNF) with a concrete example.', 'Theory', 'Beginner', 10, 'BCNF requires every determinant of a non-trivial functional dependency to be a superkey, whereas 3NF permits a prime attribute on the right-hand side.'),
    (3, 'Design a distributed rate limiter that handles 100k requests per second across multiple API gateway nodes.', 'System Design', 'Advanced', 40, 'Combine sliding-window counters or token buckets backed by sharded Redis clusters with atomic Lua scripts.'),
    (4, 'Describe a situation where you resolved a disagreement in a team project while meeting a tight deadline.', 'Behavioral', 'Beginner', 10, 'Structure the response using the STAR framework: Situation, Task, Action, and measurable Result.');

INSERT IGNORE INTO Question_Topic (Question_ID, Topic_ID) VALUES
    (1, 1),
    (2, 2),
    (3, 3),
    (4, 2);

INSERT IGNORE INTO Practice_Session (
    Session_ID, Candidate_ID, Start_Time, End_Time, Score, Status, Session_Type
) VALUES
    (1, 1, '2026-10-10 10:00:00', '2026-10-10 10:45:00', 88.50, 'Completed', 'DSA Timed Practice'),
    (2, 1, '2026-10-12 15:00:00', '2026-10-12 15:40:00', 92.00, 'Completed', 'SQL & DBMS Practice'),
    (3, 1, '2026-10-14 18:00:00', '2026-10-14 18:10:00', NULL, 'Abandoned', 'System Design Drill'),
    (4, 2, '2026-10-15 09:30:00', '2026-10-15 10:20:00', 81.00, 'Completed', 'Technical Practice');

INSERT IGNORE INTO Interviewer (
    Interviewer_ID, First_Name, Last_Name, Email, Phone, Expertise, Status
) VALUES
    (1, 'Rohan', 'Mehta', 'rohan.mehta@example.com', '+91-9900112233', 'DSA, System Design & Backend Architecture', 'Active'),
    (2, 'Priya', 'Nair', 'priya.nair@example.com', '+91-9900445566', 'Database Systems & Cloud Engineering', 'Active'),
    (3, 'Vikram', 'Singh', 'vikram.singh@example.com', '+91-9900778899', 'Behavioral & Engineering Leadership', 'On Leave');

INSERT IGNORE INTO Mock_Interview (
    Mock_Interview_ID, Candidate_ID, Interviewer_ID, Scheduled_Date, Scheduled_Time, Mode, Status, Overall_Score
) VALUES
    (1, 1, 1, '2026-10-18', '11:00:00', 'Online', 'Completed', 86.00),
    (2, 1, 2, '2026-10-22', '16:00:00', 'Online', 'Scheduled', NULL),
    (3, 2, 1, '2026-10-19', '14:00:00', 'In-Person', 'Completed', 79.50);

INSERT IGNORE INTO Assessment (
    Assessment_ID, Assessment_Name, Assessment_Type, Duration_Minutes, Total_Marks, Difficulty_Level
) VALUES
    (1, 'SDE-1 Coding & Problem Solving', 'Coding', 60, 100.00, 'Intermediate'),
    (2, 'Database & System Architecture Test', 'Technical', 45, 75.00, 'Advanced');

INSERT IGNORE INTO Assessment_Question (
    Assessment_Question_ID, Assessment_ID, Question_ID, Marks, Question_Order
) VALUES
    (1, 1, 1, 50.00, 1),
    (2, 1, 2, 50.00, 2),
    (3, 2, 3, 50.00, 1),
    (4, 2, 2, 25.00, 2);

INSERT IGNORE INTO Submission (
    Submission_ID, Candidate_ID, Assessment_Question_ID, Submitted_At, Answer_Text, Code_Text, Score, Result_Status
) VALUES
    (1, 1, 1, '2026-10-16 14:25:00', 'Implemented Dijkstra using priority queue with adjacency list.', 'vector<int> dijkstra(int V, vector<vector<pair<int,int>>>& adj, int src) { /* ... */ }', 48.00, 'Evaluated'),
    (2, 1, 2, '2026-10-16 14:40:00', 'BCNF eliminates every non-superkey determinant, removing redundancy caused by overlapping candidate keys.', NULL, 46.00, 'Evaluated'),
    (3, 2, 1, '2026-10-17 11:10:00', 'Initial BFS/Dijkstra draft submitted for review.', 'def shortest_path(n, edges, src): pass', NULL, 'Pending');

INSERT IGNORE INTO Feedback (
    Feedback_ID, Candidate_ID, Mock_Interview_ID, Comments, Technical_Score, Communication_Score, Problem_Solving_Score, Feedback_Date
) VALUES
    (1, 1, 1, 'Strong algorithmic reasoning and clear explanation of edge cases; keep refining time-complexity trade-offs.', 88.00, 84.00, 86.00, '2026-10-18'),
    (2, 2, 3, 'Good grasp of fundamentals; practice articulating system constraints earlier in the discussion.', 80.00, 78.00, 80.50, '2026-10-19');

INSERT IGNORE INTO Interview_Schedule (
    Schedule_ID, Candidate_ID, Company_ID, Role_ID, Interview_Date, Interview_Time, Mode, Status, Meeting_Link
) VALUES
    (1, 1, 1, 1, '2026-10-28', '10:30:00', 'Online', 'Scheduled', 'https://meet.example.com/technova-sde1-001'),
    (2, 2, 2, 2, '2026-10-29', '15:00:00', 'Online', 'Scheduled', 'https://meet.example.com/datapulse-de-002'),
    (3, 3, 3, 3, '2026-10-20', '11:00:00', 'In-Person', 'Completed', NULL);


-- PHASE 4: CURSORS, STORED FUNCTIONS, STORED PROCEDURES & TRIGGERS

DELIMITER $$

-- 1. Cursor Program 1: Candidate-Wise Practice Activity Report
DROP PROCEDURE IF EXISTS candidate_practice_activity_report$$
CREATE PROCEDURE candidate_practice_activity_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_session_id INT;
    DECLARE v_candidate_id INT;
    DECLARE v_candidate_name VARCHAR(125);
    DECLARE v_start_time DATETIME;
    DECLARE v_end_time DATETIME;
    DECLARE v_score DECIMAL(6,2);
    DECLARE v_status VARCHAR(20);
    DECLARE v_session_type VARCHAR(60);

    DECLARE practice_cursor CURSOR FOR
        SELECT ps.Session_ID, c.Candidate_ID,
               CONCAT(c.First_Name, ' ', c.Last_Name),
               ps.Start_Time, ps.End_Time, ps.Score,
               ps.Status, ps.Session_Type
        FROM Practice_Session ps
        INNER JOIN Candidate c
            ON ps.Candidate_ID = c.Candidate_ID
        ORDER BY c.Candidate_ID, ps.Start_Time;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS temp_practice_activity;
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS temp_practice_activity;
    CREATE TEMPORARY TABLE temp_practice_activity (
        Session_ID INT,
        Candidate_ID INT,
        Candidate_Name VARCHAR(125),
        Start_Time DATETIME,
        End_Time DATETIME,
        Score DECIMAL(6,2),
        Status VARCHAR(20),
        Session_Type VARCHAR(60)
    );

    OPEN practice_cursor;

    practice_loop: LOOP
        FETCH practice_cursor INTO
            v_session_id, v_candidate_id, v_candidate_name,
            v_start_time, v_end_time, v_score, v_status, v_session_type;

        IF v_done = 1 THEN
            LEAVE practice_loop;
        END IF;

        INSERT INTO temp_practice_activity
        VALUES (v_session_id, v_candidate_id, v_candidate_name,
                v_start_time, v_end_time, v_score, v_status, v_session_type);
    END LOOP;

    CLOSE practice_cursor;

    SELECT * FROM temp_practice_activity
    ORDER BY Candidate_ID, Start_Time;

    SELECT Candidate_ID, Candidate_Name,
           COUNT(*) AS Total_Sessions,
           SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed_Sessions,
           SUM(CASE WHEN Status = 'Abandoned' THEN 1 ELSE 0 END) AS Abandoned_Sessions,
           ROUND(AVG(CASE WHEN Status = 'Completed' THEN Score END), 2) AS Average_Completed_Score
    FROM temp_practice_activity
    GROUP BY Candidate_ID, Candidate_Name
    ORDER BY Candidate_ID;

    DROP TEMPORARY TABLE IF EXISTS temp_practice_activity;
END$$

-- 2. Cursor Program 2: Assessment-Wise Candidate Submission Report
DROP PROCEDURE IF EXISTS assessment_submission_report$$
CREATE PROCEDURE assessment_submission_report(IN p_assessment_id INT)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_submission_id INT;
    DECLARE v_candidate_name VARCHAR(125);
    DECLARE v_question_order INT;
    DECLARE v_question_type VARCHAR(30);
    DECLARE v_max_marks DECIMAL(6,2);
    DECLARE v_score DECIMAL(6,2);
    DECLARE v_result_status VARCHAR(20);
    DECLARE v_submitted_at DATETIME;

    DECLARE submission_cursor CURSOR FOR
        SELECT s.Submission_ID,
               CONCAT(c.First_Name, ' ', c.Last_Name),
               aq.Question_Order, q.Question_Type,
               aq.Marks, s.Score, s.Result_Status, s.Submitted_At
        FROM Submission s
        INNER JOIN Candidate c ON s.Candidate_ID = c.Candidate_ID
        INNER JOIN Assessment_Question aq
            ON s.Assessment_Question_ID = aq.Assessment_Question_ID
        INNER JOIN Question q ON aq.Question_ID = q.Question_ID
        WHERE aq.Assessment_ID = p_assessment_id
        ORDER BY s.Submitted_At, s.Submission_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS temp_assessment_submissions;
        RESIGNAL;
    END;

    IF NOT EXISTS (SELECT 1 FROM Assessment WHERE Assessment_ID = p_assessment_id) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Assessment ID does not exist';
    END IF;

    DROP TEMPORARY TABLE IF EXISTS temp_assessment_submissions;
    CREATE TEMPORARY TABLE temp_assessment_submissions (
        Submission_ID INT,
        Candidate_Name VARCHAR(125),
        Question_Order INT,
        Question_Type VARCHAR(30),
        Maximum_Marks DECIMAL(6,2),
        Obtained_Score DECIMAL(6,2),
        Result_Status VARCHAR(20),
        Submitted_At DATETIME
    );

    OPEN submission_cursor;

    submission_loop: LOOP
        FETCH submission_cursor INTO
            v_submission_id, v_candidate_name, v_question_order,
            v_question_type, v_max_marks, v_score,
            v_result_status, v_submitted_at;

        IF v_done = 1 THEN
            LEAVE submission_loop;
        END IF;

        INSERT INTO temp_assessment_submissions
        VALUES (v_submission_id, v_candidate_name, v_question_order,
                v_question_type, v_max_marks, v_score,
                v_result_status, v_submitted_at);
    END LOOP;

    CLOSE submission_cursor;

    SELECT * FROM temp_assessment_submissions
    ORDER BY Submitted_At, Submission_ID;

    SELECT COUNT(*) AS Total_Submissions,
           SUM(CASE WHEN Result_Status = 'Evaluated' THEN 1 ELSE 0 END) AS Evaluated_Submissions,
           SUM(CASE WHEN Result_Status = 'Pending' THEN 1 ELSE 0 END) AS Pending_Submissions,
           ROUND(AVG(CASE WHEN Result_Status = 'Evaluated' THEN Obtained_Score END), 2)
               AS Average_Evaluated_Score
    FROM temp_assessment_submissions;

    DROP TEMPORARY TABLE IF EXISTS temp_assessment_submissions;
END$$

-- 3. Stored Function 1: Calculate Candidate's Average Completed Practice Score
DROP FUNCTION IF EXISTS calculate_candidate_average_practice_score$$
CREATE FUNCTION calculate_candidate_average_practice_score(p_candidate_id INT)
RETURNS DECIMAL(6,2)
READS SQL DATA
BEGIN
    DECLARE v_average DECIMAL(6,2) DEFAULT NULL;

    SELECT ROUND(AVG(Score), 2)
    INTO v_average
    FROM Practice_Session
    WHERE Candidate_ID = p_candidate_id
      AND Status = 'Completed'
      AND Score IS NOT NULL;

    RETURN v_average;
END$$

-- 4. Stored Function 2: Count Completed Mock Interviews
DROP FUNCTION IF EXISTS count_candidate_completed_mock_interviews$$
CREATE FUNCTION count_candidate_completed_mock_interviews(p_candidate_id INT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_total
    FROM Mock_Interview
    WHERE Candidate_ID = p_candidate_id
      AND Status = 'Completed';

    RETURN v_total;
END$$

-- 5. Stored Procedure 1: Complete Candidate Progress Report
DROP PROCEDURE IF EXISTS candidate_progress_report$$
CREATE PROCEDURE candidate_progress_report(IN p_candidate_id INT)
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM Candidate WHERE Candidate_ID = p_candidate_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Candidate ID does not exist';
    END IF;

    SELECT Candidate_ID,
           CONCAT(First_Name, ' ', Last_Name) AS Candidate_Name,
           Email, College, Graduation_Year, Experience_Level
    FROM Candidate
    WHERE Candidate_ID = p_candidate_id;

    SELECT COUNT(*) AS Total_Practice_Sessions,
           SUM(CASE WHEN Status = 'Completed' THEN 1 ELSE 0 END) AS Completed_Sessions,
           ROUND(AVG(CASE WHEN Status = 'Completed' THEN Score END), 2)
               AS Average_Completed_Score
    FROM Practice_Session
    WHERE Candidate_ID = p_candidate_id;

    SELECT COUNT(*) AS Total_Submissions,
           SUM(CASE WHEN s.Result_Status = 'Evaluated' THEN 1 ELSE 0 END)
               AS Evaluated_Submissions,
           ROUND(AVG(CASE WHEN s.Result_Status = 'Evaluated' THEN s.Score END), 2)
               AS Average_Evaluated_Assessment_Score
    FROM Submission s
    WHERE s.Candidate_ID = p_candidate_id;

    SELECT mi.Mock_Interview_ID, mi.Scheduled_Date, mi.Scheduled_Time,
           mi.Mode, mi.Status, mi.Overall_Score,
           f.Technical_Score, f.Communication_Score,
           f.Problem_Solving_Score, f.Comments
    FROM Mock_Interview mi
    LEFT JOIN Feedback f
        ON mi.Mock_Interview_ID = f.Mock_Interview_ID
    WHERE mi.Candidate_ID = p_candidate_id
    ORDER BY mi.Scheduled_Date DESC, mi.Scheduled_Time DESC;
END$$

-- 6. Stored Procedure 2: Practice Session Registration with Validation
DROP PROCEDURE IF EXISTS register_practice_session$$
CREATE PROCEDURE register_practice_session(
    IN p_candidate_id INT,
    IN p_start_time DATETIME,
    IN p_session_type VARCHAR(60)
)
BEGIN
    DECLARE v_new_session_id INT;

    IF NOT EXISTS (
        SELECT 1 FROM Candidate WHERE Candidate_ID = p_candidate_id
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid Candidate ID';
    END IF;

    IF p_start_time IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Start time is required';
    END IF;

    IF p_session_type IS NULL OR TRIM(p_session_type) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Session type cannot be empty';
    END IF;

    INSERT INTO Practice_Session
        (Candidate_ID, Start_Time, End_Time, Score, Status, Session_Type)
    VALUES
        (p_candidate_id, p_start_time, NULL, NULL, 'Started', p_session_type);

    SET v_new_session_id = LAST_INSERT_ID();

    SELECT v_new_session_id AS New_Session_ID,
           'Practice session registered successfully' AS Message;
END$$

-- 7. Trigger Rule Set 1: Prevent Invalid Practice Session Time Values
DROP TRIGGER IF EXISTS validate_practice_session_times_insert$$
CREATE TRIGGER validate_practice_session_times_insert
BEFORE INSERT ON Practice_Session
FOR EACH ROW
BEGIN
    IF NEW.End_Time IS NOT NULL
       AND NEW.End_Time < NEW.Start_Time THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid session time: End_Time cannot be earlier than Start_Time';
    END IF;
END$$

DROP TRIGGER IF EXISTS validate_practice_session_times_update$$
CREATE TRIGGER validate_practice_session_times_update
BEFORE UPDATE ON Practice_Session
FOR EACH ROW
BEGIN
    IF NEW.End_Time IS NOT NULL
       AND NEW.End_Time < NEW.Start_Time THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid session time: End_Time cannot be earlier than Start_Time';
    END IF;
END$$

-- 8. Trigger Rule Set 2: Validate Submission Score Against Maximum Marks
DROP TRIGGER IF EXISTS validate_submission_score_insert$$
CREATE TRIGGER validate_submission_score_insert
BEFORE INSERT ON Submission
FOR EACH ROW
BEGIN
    DECLARE v_max_marks DECIMAL(6,2);

    SELECT Marks
    INTO v_max_marks
    FROM Assessment_Question
    WHERE Assessment_Question_ID = NEW.Assessment_Question_ID;

    IF NEW.Score IS NOT NULL
       AND (NEW.Score < 0 OR NEW.Score > v_max_marks) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid submission score: score must be between zero and maximum marks';
    END IF;
END$$

DROP TRIGGER IF EXISTS validate_submission_score_update$$
CREATE TRIGGER validate_submission_score_update
BEFORE UPDATE ON Submission
FOR EACH ROW
BEGIN
    DECLARE v_max_marks DECIMAL(6,2);

    SELECT Marks
    INTO v_max_marks
    FROM Assessment_Question
    WHERE Assessment_Question_ID = NEW.Assessment_Question_ID;

    IF NEW.Score IS NOT NULL
       AND (NEW.Score < 0 OR NEW.Score > v_max_marks) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid submission score: score must be between zero and maximum marks';
    END IF;
END$$

DELIMITER ;


-- VERIFICATION QUERIES (PHASE 3 & PHASE 4)


SHOW TABLES;

SELECT 'Candidate' AS Table_Name, COUNT(*) AS Total_Records FROM Candidate
UNION ALL SELECT 'Company', COUNT(*) FROM Company
UNION ALL SELECT 'Job_Role', COUNT(*) FROM Job_Role
UNION ALL SELECT 'Topic', COUNT(*) FROM Topic
UNION ALL SELECT 'Question', COUNT(*) FROM Question
UNION ALL SELECT 'Question_Topic', COUNT(*) FROM Question_Topic
UNION ALL SELECT 'Practice_Session', COUNT(*) FROM Practice_Session
UNION ALL SELECT 'Interviewer', COUNT(*) FROM Interviewer
UNION ALL SELECT 'Mock_Interview', COUNT(*) FROM Mock_Interview
UNION ALL SELECT 'Assessment', COUNT(*) FROM Assessment
UNION ALL SELECT 'Assessment_Question', COUNT(*) FROM Assessment_Question
UNION ALL SELECT 'Submission', COUNT(*) FROM Submission
UNION ALL SELECT 'Feedback', COUNT(*) FROM Feedback
UNION ALL SELECT 'Interview_Schedule', COUNT(*) FROM Interview_Schedule;

-- Phase 3 JOIN Verification
SELECT
    mi.Mock_Interview_ID,
    CONCAT(c.First_Name, ' ', c.Last_Name) AS Candidate_Name,
    CONCAT(i.First_Name, ' ', i.Last_Name) AS Interviewer_Name,
    mi.Scheduled_Date,
    mi.Overall_Score,
    f.Technical_Score,
    f.Communication_Score
FROM Mock_Interview mi
INNER JOIN Candidate c ON mi.Candidate_ID = c.Candidate_ID
INNER JOIN Interviewer i ON mi.Interviewer_ID = i.Interviewer_ID
LEFT JOIN Feedback f ON mi.Mock_Interview_ID = f.Mock_Interview_ID;

SELECT
    s.Submission_ID,
    CONCAT(c.First_Name, ' ', c.Last_Name) AS Candidate_Name,
    a.Assessment_Name,
    q.Question_Type,
    aq.Marks AS Max_Marks,
    s.Score AS Obtained_Score,
    s.Result_Status
FROM Submission s
INNER JOIN Candidate c ON s.Candidate_ID = c.Candidate_ID
INNER JOIN Assessment_Question aq ON s.Assessment_Question_ID = aq.Assessment_Question_ID
INNER JOIN Assessment a ON aq.Assessment_ID = a.Assessment_ID
INNER JOIN Question q ON aq.Question_ID = q.Question_ID;

SELECT
    q.Question_ID,
    q.Question_Type,
    q.Difficulty_Level,
    t.Topic_ID,
    t.Topic_Name,
    t.Category
FROM Question q
INNER JOIN Question_Topic qt ON q.Question_ID = qt.Question_ID
INNER JOIN Topic t ON qt.Topic_ID = t.Topic_ID;

SELECT
    sch.Schedule_ID,
    CONCAT(c.First_Name, ' ', c.Last_Name) AS Candidate_Name,
    comp.Company_Name,
    jr.Role_Name,
    sch.Interview_Date,
    sch.Mode,
    sch.Status
FROM Interview_Schedule sch
INNER JOIN Candidate c ON sch.Candidate_ID = c.Candidate_ID
INNER JOIN Company comp ON sch.Company_ID = comp.Company_ID
INNER JOIN Job_Role jr ON sch.Role_ID = jr.Role_ID;

-- Phase 4 Routines Verification
CALL candidate_practice_activity_report();
CALL assessment_submission_report(1);
SELECT calculate_candidate_average_practice_score(1) AS Average_Completed_Practice_Score;
SELECT count_candidate_completed_mock_interviews(1) AS Completed_Mock_Interviews;
CALL candidate_progress_report(1);
