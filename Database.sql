USE master;
GO
CREATE DATABASE test
ON PRIMARY
(
    NAME = Firefighter_Station1,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS01\MSSQL\DATA\Firefighter_Station1.mdf',
    SIZE = 10MB,
    MAXSIZE = 15MB,
    FILEGROWTH = 20%
),

(
    NAME = Firefighter_Station2,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS01\MSSQL\DATA\Firefighter_Station2.ndf',
    SIZE = 10MB,
    MAXSIZE = 150MB,
    FILEGROWTH = 50MB
)

LOG ON
(
    NAME = Firefighter_Station_log1,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS01\MSSQL\DATA\Firefighter_Station_log1.ldf',
    SIZE = 50MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 10MB
),

(
    NAME = Firefighter_Station_log2,
    FILENAME = 'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS01\MSSQL\DATA\Firefighter_Station_log2.ldf',
    SIZE = 30MB,
    MAXSIZE = 200MB,
    FILEGROWTH = 20%
);
GO

USE test
GO

CREATE TABLE Station (
    StationID INT IDENTITY(1,1),
    StationName VARCHAR(100) NOT NULL,
    Address VARCHAR(200) NOT NULL,
    City VARCHAR(50) NOT NULL,
    PhoneNumber VARCHAR(15) NOT NULL,
    NumberOfParkSlots INT NOT NULL
        CONSTRAINT DF_Station_ParkSlots DEFAULT 0,
    FoundedDate DATE NOT NULL
        CONSTRAINT DF_Station_FoundedDate DEFAULT GETDATE(),
    Status VARCHAR(20) NOT NULL
        CONSTRAINT DF_Station_Status DEFAULT 'active',
    CONSTRAINT PK_Station PRIMARY KEY (StationID),
    CONSTRAINT UQ_Station_StationName UNIQUE (StationName),
    CONSTRAINT UQ_Station_Phone UNIQUE (PhoneNumber),
    CONSTRAINT CK_Station_ParkSlots
        CHECK (NumberOfParkSlots >= 0),
    CONSTRAINT CK_Station_Status
        CHECK (Status IN ('active', 'under renovation', 'closed'))
);
GO

CREATE TABLE Firefighter (
    FirefighterID INT IDENTITY(1,1),
    StationID INT NOT NULL,
    FullName VARCHAR(100) NOT NULL,
    NationalID CHAR(14) NOT NULL,
    Phone VARCHAR(15) NULL,
    Salary DECIMAL(10,2) NOT NULL,
    RankTitle VARCHAR(30) NOT NULL,
    HireDate DATE NOT NULL
        CONSTRAINT DF_Firefighter_HireDate DEFAULT GETDATE(),
    Status VARCHAR(15) NOT NULL
        CONSTRAINT DF_Firefighter_Status DEFAULT 'active',
    CONSTRAINT PK_Firefighter PRIMARY KEY (FirefighterID),
    CONSTRAINT FK_Firefighter_Station
        FOREIGN KEY (StationID)
        REFERENCES Station(StationID),
    CONSTRAINT UQ_Firefighter_NationalID UNIQUE (NationalID),
    CONSTRAINT CK_Firefighter_Salary
        CHECK (Salary > 0),
    CONSTRAINT CK_Firefighter_Status
        CHECK (Status IN ('active', 'onLeave', 'retired'))
);
GO


CREATE TABLE Truck (
    TruckID INT IDENTITY(1,1),
    StationID INT NOT NULL,
    PlateNumber VARCHAR(15) NOT NULL,
    TruckType VARCHAR(30) NOT NULL,
    WaterCapacityLiters INT NOT NULL,
    Status VARCHAR(15) NOT NULL
        CONSTRAINT DF_Truck_Status DEFAULT 'available',
    CONSTRAINT PK_Truck PRIMARY KEY (TruckID),
    CONSTRAINT FK_Truck_Station
        FOREIGN KEY (StationID)
        REFERENCES Station(StationID),
    CONSTRAINT UQ_Truck_PlateNumber UNIQUE (PlateNumber),
    CONSTRAINT CK_Truck_WaterCapacity
        CHECK (WaterCapacityLiters > 0),
    CONSTRAINT CK_Truck_Status
        CHECK (Status IN ('available', 'on mission', 'maintenance'))
);
GO

CREATE TABLE IncidentType (
    IncidentTypeID INT IDENTITY(1,1),
    TypeName VARCHAR(50) NOT NULL,
    Description VARCHAR(200) NULL,
    CONSTRAINT PK_IncidentType PRIMARY KEY (IncidentTypeID),
    CONSTRAINT UQ_IncidentType_TypeName UNIQUE (TypeName)
);
GO

CREATE TABLE Incidents (
    Incident_ID INT IDENTITY(1,1),
    IncidentTypeID INT NOT NULL,
    StationID INT NOT NULL,
    Address VARCHAR(200) NOT NULL,
    Reported_At DATETIME NOT NULL
        CONSTRAINT DF_Incident_ReportedAt DEFAULT GETDATE(),
    ClosedAt DATETIME NULL,
    DangerLevel TINYINT NOT NULL,
    CasualtiesCount INT NOT NULL
        CONSTRAINT DF_Incident_Casualties DEFAULT 0,
    Damage DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Incident_Damage DEFAULT 0,
    Status VARCHAR(15) NOT NULL
        CONSTRAINT DF_Incident_Status DEFAULT 'reported',
    CONSTRAINT PK_Incident PRIMARY KEY (Incident_ID),
    CONSTRAINT FK_Incident_IncidentType
        FOREIGN KEY (IncidentTypeID)
        REFERENCES IncidentType(IncidentTypeID),
    CONSTRAINT FK_Incident_Station
        FOREIGN KEY (StationID)
        REFERENCES Station(StationID),
    CONSTRAINT CK_Incident_DangerLevel
        CHECK (DangerLevel BETWEEN 1 AND 5),
    CONSTRAINT CK_Incident_Casualties
        CHECK (CasualtiesCount >= 0),
    CONSTRAINT CK_Incident_Damage
        CHECK (Damage >= 0),
    CONSTRAINT CK_Incident_Status
        CHECK (Status IN ('reported', 'in progress', 'closed')),
    CONSTRAINT CK_Incident_Dates
        CHECK (ClosedAt IS NULL OR ClosedAt >= Reported_At)
);
GO

CREATE TABLE Incident_Firefighter (
    Incident_ID INT NOT NULL,
    FirefighterID INT NOT NULL,
    RoleInIncident VARCHAR(30) NOT NULL
        CONSTRAINT DF_IncFF_Role DEFAULT 'responder',
    AssignedAt DATETIME NOT NULL
        CONSTRAINT DF_IncFF_AssignedAt DEFAULT GETDATE(),
    CONSTRAINT PK_Incident_Firefighter
        PRIMARY KEY (Incident_ID, FirefighterID),
    CONSTRAINT FK_IncFF_Incident
        FOREIGN KEY (Incident_ID)
        REFERENCES Incidents(Incident_ID),
    CONSTRAINT FK_IncFF_Firefighter
        FOREIGN KEY (FirefighterID)
        REFERENCES Firefighter(FirefighterID),
    CONSTRAINT CK_IncFF_Role
        CHECK (RoleInIncident IN ('commander', 'driver', 'responder', 'medic'))
);
GO

CREATE TABLE Incident_Truck (
    Incident_ID INT NOT NULL,
    TruckID INT NOT NULL,
    DispatchTime DATETIME NOT NULL
        CONSTRAINT DF_IncTruck_Dispatch DEFAULT GETDATE(),
    ArrivalTime DATETIME NULL,
    CONSTRAINT PK_Incident_Truck
        PRIMARY KEY (Incident_ID, TruckID),
    CONSTRAINT FK_IncTruck_Incident
        FOREIGN KEY (Incident_ID)
        REFERENCES Incidents(Incident_ID),
    CONSTRAINT FK_IncTruck_Truck
        FOREIGN KEY (TruckID)
        REFERENCES Truck(TruckID),
    CONSTRAINT CK_IncTruck_Times
        CHECK (ArrivalTime IS NULL OR ArrivalTime >= DispatchTime)
);
GO

CREATE TABLE Reports (
    Report_ID INT IDENTITY(1,1),
    Incident_ID INT NOT NULL,
    Report_Date DATE NOT NULL
        CONSTRAINT DF_Reports_Date DEFAULT GETDATE(),
    Report_Description VARCHAR(500) NULL,
    Reports_Status VARCHAR(30) NOT NULL
        CONSTRAINT DF_Reports_Status DEFAULT 'Pending',
    CONSTRAINT PK_Reports PRIMARY KEY (Report_ID),
    CONSTRAINT FK_Reports_Incident
        FOREIGN KEY (Incident_ID)
        REFERENCES Incidents(Incident_ID),
    CONSTRAINT CK_Reports_Status
        CHECK (Reports_Status IN ('Pending', 'Complete'))
);
GO

CREATE TABLE Equipment (
    Equipment_ID INT IDENTITY(1,1),
    Equipment_Name VARCHAR(100) NOT NULL,
    Quantity INT NOT NULL,
    CONSTRAINT PK_Equipment PRIMARY KEY (Equipment_ID),
    CONSTRAINT CK_Equipment_Quantity
        CHECK (Quantity >= 0)
);
GO

INSERT INTO Station
(StationName, Address, City, PhoneNumber,NumberOfParkSlots, FoundedDate, Status)
VALUES
('Station A','Nasr City Street','Cairo','01011111111',10,'2010-01-01','active'),
('Station B','Giza Street','Giza','01022222222',8,'2012-05-10','active'),
('Station C','Alex Street','Alexandria','01033333333',12, '2015-03-15','active'),
('Station D','Mansoura Street','Mansoura','01044444444',6, '2018-07-20','under renovation'),
('Station E','Tanta Street','Tanta','01055555555',9,'2020-02-11','active');
GO

INSERT INTO Firefighter
(StationID, FullName, NationalID, Phone,Salary, RankTitle, HireDate, Status)
VALUES
(1,'Ahmed Ali','30000000000001','01111111111',8000,'Captain','2020-01-01','active'),
(2,'Mohamed Hassan','30000000000002','01122222222',6500,'Lieutenant','2021-03-15','active'),
(3,'Omar Khaled','30000000000003','01133333333',5500,'Sergeant','2022-06-10','active'),
(4,'Ali Mahmoud','30000000000004','01144444444',5000,'Firefighter','2023-02-01','onLeave'),
(5,'Youssef Samir','30000000000005','01155555555',6000,'Firefighter','2021-09-20','active');
GO

INSERT INTO Truck
(StationID, PlateNumber, TruckType, WaterCapacityLiters, Status)
VALUES
(1, 'ABC123', 'Water Truck',  5000, 'available'),
(2, 'DEF456', 'Rescue Truck', 3000, 'on mission'),
(3, 'GHI789', 'Water Truck',  6000, 'available'),
(4, 'JKL012', 'Fire Engine',  4000, 'maintenance'),
(5, 'MNO345', 'Fire Engine',  5500, 'available');
GO

INSERT INTO IncidentType (TypeName)
VALUES
('Building Fire'),
('Car Accident'),
('Rescue');
GO

INSERT INTO IncidentType (TypeName, Description)
VALUES
('Forest Fire','Fire in forest areas'),
('Industrial Fire','Fire in industrial buildings');
GO

INSERT INTO Incidents
(IncidentTypeID, StationID, Address, Reported_At,ClosedAt,DangerLevel, CasualtiesCount, Damage, Status)
VALUES
(1, 1, 'Nasr City','2026-01-01 10:00', '2026-01-01 14:00',5,2,50000,'closed'),
(2, 2, 'Giza','2026-01-02 12:00', NULL,3, 0, 10000, 'in progress'),
(3, 3, 'Alexandria','2026-01-03 15:00', NULL,2,1,5000,'reported'),
(4, 4, 'Mansoura','2026-01-04 09:00','2026-01-04 13:00', 4, 3, 30000, 'closed'),
(5, 5, 'Tanta','2026-01-05 18:00', NULL,1,0,2000,'reported'),
(1, 1, 'Heliopolis','2026-01-07 08:00', NULL,2,0,1000,'reported');
GO

INSERT INTO Incident_Firefighter
(Incident_ID, FirefighterID, RoleInIncident)
VALUES
(1, 1, 'commander'),
(2, 2, 'driver'),
(3, 3, 'responder'),
(4, 4, 'medic'),
(5, 5, 'responder');
GO

INSERT INTO Incident_Truck
(Incident_ID, TruckID, DispatchTime)
VALUES
(1, 1,'2026-01-01 10:10'),
(2, 2,'2026-01-02 12:10'),
(3, 3,'2026-01-03 15:10'),
(4, 4,'2026-01-04 09:10'),
(5, 5,'2026-01-05 18:10');
GO

INSERT INTO Reports
(Incident_ID, Report_Date, Report_Description, Reports_Status)
VALUES
(1,'2026-01-01','Building fire report','Complete'),
(2,'2026-01-02','Car accident report','Pending'),
(3,'2026-01-03','Rescue report','Complete'),
(4,'2026-01-04','Forest fire report','Pending'),
(5,'2026-01-05','Industrial fire report','Complete'),
(1,'2026-01-06','Temporary report for deletion','Pending');
GO

INSERT INTO Equipment (Equipment_Name, Quantity)
VALUES
('Fire Extinguisher',20),
('Protective Suit',15),
('Water Hose',30),
('Oxygen Tank',10),
('Fire Helmet',25),
('First Aid Kit',12);
GO

UPDATE Firefighter
SET Salary = 9000
WHERE FirefighterID = 1;
GO

UPDATE Truck
SET Status = 'maintenance'
WHERE TruckID = 3;
GO

TRUNCATE TABLE Equipment;
GO
INSERT INTO Equipment (Equipment_Name, Quantity)
VALUES
('Fire Extinguisher',20),
('Protective Suit',15),
('Water Hose',30),
('Oxygen Tank',10),
('Fire Helmet',25),
('First Aid Kit',12);
GO

DELETE FROM Reports
WHERE Report_Description = 'Temporary report for deletion';
GO

DELETE FROM Equipment
WHERE Equipment_Name = 'First Aid Kit';
GO

SELECT
    f.FullName AS Firefighter_Name,
    f.Salary   AS Monthly_Salary
FROM Firefighter AS f
WHERE f.Salary > 5000 AND f.Status = 'active'
ORDER BY f.Salary ASC;
GO

SELECT
    f.FullName,f.RankTitle,f.Salary
FROM Firefighter AS f
WHERE f.FullName LIKE 'A%'
   OR f.FullName LIKE 'M%'
ORDER BY f.Salary DESC;
GO

SELECT
    t.PlateNumber,t.TruckType,t.WaterCapacityLiters
FROM Truck AS t
WHERE t.StationID IN (1, 2, 3) AND t.WaterCapacityLiters BETWEEN 3000 AND 6000
ORDER BY t.WaterCapacityLiters DESC;
GO

SELECT
    f.FullName,f.Salary
FROM Firefighter AS f
WHERE f.Salary > (SELECT AVG (Salary) FROM Firefighter);
GO

SELECT
    s.StationName,f.FullName,f.RankTitle
FROM Station AS s INNER JOIN Firefighter AS f
    ON s.StationID = f.StationID;
GO

SELECT
    s.StationName,t.PlateNumber,t.Status
FROM Station AS s LEFT JOIN Truck AS t
    ON s.StationID = t.StationID;
GO

SELECT
    s.StationName,i.Incident_ID,i.Address
FROM Station AS s RIGHT JOIN Incidents AS i
    ON s.StationID = i.StationID;
GO

SELECT
    f.FullName,i.Incident_ID,i.RoleInIncident
FROM Firefighter AS f
FULL OUTER JOIN Incident_Firefighter AS i
    ON f.FirefighterID = i.FirefighterID;
GO

SELECT
    s.StationName,f.FullName,i.Address,i.DangerLevel
FROM Station AS s INNER JOIN Firefighter AS f
    ON s.StationID = f.StationID INNER JOIN Incidents AS i
    ON s.StationID = i.StationID;
GO

SELECT
    r.Report_ID,r.Report_Date,r.Reports_Status,i.Incident_ID,i.Address,i.Status AS Incident_Status
FROM Reports AS r RIGHT JOIN Incidents AS i
    ON r.Incident_ID = i.Incident_ID
ORDER BY i.Incident_ID;
GO

SELECT
    i.Incident_ID,i.Address,r.Report_ID,r.Report_Description,r.Reports_Status
FROM Incidents AS i
FULL OUTER JOIN Reports AS r
    ON i.Incident_ID = r.Incident_ID
ORDER BY i.Incident_ID;
GO

SELECT COUNT(*) AS Total_Firefighters FROM Firefighter;
GO
SELECT SUM(Salary) AS Total_Salaries FROM Firefighter;
GO
SELECT AVG(Salary) AS Average_Salary FROM Firefighter;
GO
SELECT MAX(Salary) AS Highest_Salary FROM Firefighter;
GO
SELECT MIN(Salary) AS Lowest_Salary FROM Firefighter;
GO

SELECT COUNT(*) AS Total_Incidents
FROM Incidents;
GO

SELECT SUM(Damage) AS Total_Damage
FROM Incidents;
GO

SELECT StationID, COUNT(*) AS Number_Of_Firefighters
FROM Firefighter
GROUP BY StationID;
GO

SELECT StationID,AVG(Salary) AS Average_Salary
FROM Firefighter
GROUP BY StationID
HAVING AVG(Salary) > 5000;
GO

CREATE VIEW Active_Firefighters AS SELECT FirefighterID,FullName,Salary,RankTitle
FROM Firefighter
WHERE Status = 'active';
GO

SELECT * FROM Active_Firefighters;
GO

CREATE VIEW Station_Firefighter_View AS SELECT s.StationName,f.FullName,f.RankTitle,f.Salary
FROM Station AS s INNER JOIN Firefighter AS f
    ON s.StationID = f.StationID;
GO

SELECT * FROM Station_Firefighter_View;
GO

DROP VIEW Active_Firefighters;
GO

SELECT 'Station' AS Table_Name, COUNT(*) AS Total_Rows FROM Station
UNION ALL
SELECT 'Firefighter',          COUNT(*) FROM Firefighter
UNION ALL
SELECT 'Truck',                COUNT(*) FROM Truck
UNION ALL
SELECT 'IncidentType',         COUNT(*) FROM IncidentType
UNION ALL
SELECT 'Incidents',            COUNT(*) FROM Incidents
UNION ALL
SELECT 'Incident_Firefighter', COUNT(*) FROM Incident_Firefighter
UNION ALL
SELECT 'Incident_Truck',       COUNT(*) FROM Incident_Truck
UNION ALL
SELECT 'Reports',              COUNT(*) FROM Reports
UNION ALL
SELECT 'Equipment',            COUNT(*) FROM Equipment;
GO