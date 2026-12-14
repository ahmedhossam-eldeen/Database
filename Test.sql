-- =========================    Phase One   ============================
-- SECTION 2 ...

-- Database Creation
USE master;
GO
CREATE DATABASE HOSS
-- Customized Database Creation 
ON PRIMARY
(
    NAME = test_primary,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\test_primary.mdf',
    SIZE = 3MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 10%
),

(
    NAME = test_sec,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\test_sec.ndf',
    SIZE = 3MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 10%
)

LOG ON
(
    NAME = test_log,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL17.MSSQLSERVER\MSSQL\DATA\test_log.ldf',
    SIZE = 3MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 10%
);
GO

-- Drop Database
USE MASTER;
GO
DROP DATABASE test
GO

-- Add File
ALTER DATABASE test
ADD FILE
(
NAME= test1,
size=2MB,
MAXSIZE= 4MB,
FILEGROWTH= 50%
)

--  Modify (Edit) File
ALTER DATABASE  test
MODIFY FILE (NAME = test1,
size=5MB
)

-- Delete File
ALTER DATABASE test
REMOVE FILE test1

-- SECTION 3  ...

-- Create a New Filegroup
ALTER DATABASE test
ADD FILEGROUP FG1

-- Add Secondary Files To The Filegroup
ALTER DATABASE test
ADD FILE
(
NAME= FG_FILE1,
SIZE=3MB,
MAXSIZE=10MB
)
TO FILEGROUP FG1 -- If You Want To Add More Secondary Files, You Can Alter Database And Add Files...

-- To Set The File Group "FG1" The Default One (Data Will Restored in "FG_FILE1" That is in The File Group FG1  )
ALTER DATABASE test
   MODIFY FILEGROUP FG1 DEFAULT;


-- Create New Table in "test" Database
USE test
   CREATE TABLE students
   (
   students_id int not null PRIMARY KEY,
   students_fname nvarchar(10) not null,
   students_mname nvarchar(10) not null,  
   students_lname nvarchar(10) not null, 
   student_bdate datetime
   )

-- Add Column To Table
USE test
ALTER TABLE students
ADD Mail NVARCHAR(20)

--Remove Column From Table
USE test 
ALTER TABLE students
DROP COLUMN Mail

--Remove Table 
USE test 
DROP TABLE students

-- =========================    Phase Two   ============================
    
USE test;
GO
    
INSERT INTO Incidents
(IncidentTypeID, StationID, Address, Reported_At, ClosedAt,DangerLevel, CasualtiesCount, Damage, Status)
VALUES
(1, 1, 'Nasr City',   '2026-01-01 10:00', '2026-01-01 14:00', 5, 2, 50000, 'closed'),
(2, 2, 'Giza',        '2026-01-02 12:00', NULL,               3, 0, 10000, 'in progress'),
(3, 3, 'Alexandria',  '2026-01-03 15:00', NULL,               2, 1,  5000, 'reported'),
(4, 4, 'Mansoura',    '2026-01-04 09:00', '2026-01-04 13:00', 4, 3, 30000, 'closed'),
(5, 5, 'Tanta',       '2026-01-05 18:00', NULL,               1, 0,  2000, 'reported'),
(1, 1, 'Heliopolis',  '2026-01-07 08:00', NULL,               2, 0,  1000, 'reported');
GO

INSERT INTO Reports
(Incident_ID, Report_Date, Report_Description, Reports_Status)
VALUES
(1, '2026-01-01', 'Building fire report','Complete'),
(2, '2026-01-02', 'Car accident report','Pending'),
(3, '2026-01-03', 'Rescue report','Complete'),
(4, '2026-01-04', 'Forest fire report','Pending'),
(5, '2026-01-05', 'Industrial fire report','Complete'),
(1, '2026-01-06', 'Temporary report for deletion','Pending');
GO
    
DELETE FROM Reports
WHERE Report_Description = 'Temporary report for deletion';
GO

SELECT r.Report_ID, r.Report_Date, r.Reports_Status, i.Incident_ID, i.Address, i.Status AS Incident_Status
FROM Reports AS r
RIGHT JOIN Incidents AS i
ON r.Incident_ID = i.Incident_ID
ORDER BY i.Incident_ID;
GO

SELECT i.Incident_ID,i.Address,r.Report_ID,r.Report_Description,r.Reports_Status
FROM Incidents AS i
FULL OUTER JOIN Reports AS r
ON i.Incident_ID = r.Incident_ID
ORDER BY i.Incident_ID;
GO

SELECT COUNT(*) AS Total_Incidents
FROM Incidents;
GO

SELECT SUM(Damage) AS Total_Damage
FROM Incidents;
GO
