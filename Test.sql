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

--
