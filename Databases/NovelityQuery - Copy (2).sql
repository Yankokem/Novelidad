CREATE DATABASE Novelity;
GO

USE Novelity;
GO

-- Table for storing user roles (Customer, Admin)
CREATE TABLE Roles (
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE, -- 'Customer', 'Admin'
    IsDeleted BIT DEFAULT 0
);
GO

-- Table for storing membership plans (Basic, Premium)
CREATE TABLE MembershipPlans (
    PlanID INT IDENTITY(1,1) PRIMARY KEY,
    PlanName NVARCHAR(100) NOT NULL UNIQUE, -- 'Basic', 'Premium'
    MaxSimultaneousRents INT NOT NULL, -- Basic: 3, Premium: 5
    RentDurationDays INT NOT NULL DEFAULT 7, -- Rental period
    MembershipDurationDays INT NOT NULL DEFAULT 30, -- Plan lasts 30 days
    IsDeleted BIT DEFAULT 0
);
GO

-- Main table for all users (both Customers and Admins)
CREATE TABLE Users (
    UserID INT IDENTITY(1,1) PRIMARY KEY,
    Username NVARCHAR(255) NOT NULL UNIQUE,
    Email NVARCHAR(255) NOT NULL UNIQUE,
    PasswordHash VARBINARY(256) NOT NULL,
    PasswordSalt VARBINARY(256) NOT NULL,
    FirstName NVARCHAR(100) NOT NULL,
    LastName NVARCHAR(100) NOT NULL,
    RoleID INT NOT NULL,
    PlanID INT NULL, -- NULLable, Admins might not have a plan
    MembershipStartDate DATETIME NULL,
    MembershipEndDate DATETIME NULL,
    IsActiveMembership BIT DEFAULT 0,
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID),
    FOREIGN KEY (PlanID) REFERENCES MembershipPlans(PlanID)
);
GO

CREATE INDEX idx_membership_end ON Users(MembershipEndDate, IsActiveMembership);
GO

-- Table for storing book details
CREATE TABLE Books (
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(255) NOT NULL,
    Author NVARCHAR(255) NOT NULL,
    Genre NVARCHAR(100),
    Publisher NVARCHAR(255),
    ReleaseDate DATE,
    Description NVARCHAR(MAX),
    CoverImageFileName NVARCHAR(255) NULL, -- Stores just the filename
    AverageRating DECIMAL(3, 2) DEFAULT NULL,
    TotalQuantity INT DEFAULT 1 NOT NULL,
    AvailableQuantity INT DEFAULT 1 NOT NULL,
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

-- Table for storing user ratings for books
CREATE TABLE Ratings (
    RatingID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    BookID INT NOT NULL,
    Score TINYINT NOT NULL CHECK (Score BETWEEN 1 AND 5),
    Comment NVARCHAR(MAX),
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    CONSTRAINT UniqueUserBookRating UNIQUE (UserID, BookID),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);
GO

-- Table for storing rental transactions
CREATE TABLE Rentals (
    RentalID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    BookID INT NOT NULL,
    DateRented DATETIME DEFAULT GETDATE(),
    DateDue DATETIME NOT NULL,
    DateReturned DATETIME NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);
GO

CREATE INDEX idx_user_rentals ON Rentals(UserID, DateReturned);
CREATE INDEX idx_rental_dates ON Rentals(DateRented, DateDue);
GO

-- Table for payment methods
CREATE TABLE PaymentMethods (
    PaymentMethodID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    MethodType NVARCHAR(50) NOT NULL,
    Provider NVARCHAR(100) NOT NULL,
    AccountNumberHash VARBINARY(256) NOT NULL,
    AccountLastFour CHAR(4) NOT NULL,
    ExpiryDate DATE,
    IsDefault BIT DEFAULT 0,
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID)
);
GO

-- Table for payment transactions
CREATE TABLE Payments (
    PaymentID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    PaymentMethodID INT NOT NULL,
    Amount DECIMAL(10, 2) NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending', 'Completed', 'Failed', 'Refunded')),
    Description NVARCHAR(255),
    RelatedPlanID INT NULL,
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (PaymentMethodID) REFERENCES PaymentMethods(PaymentMethodID),
    FOREIGN KEY (RelatedPlanID) REFERENCES MembershipPlans(PlanID)
);
GO

-- Insert default data
INSERT INTO Roles (RoleName) VALUES
('Admin'),
('Customer');

INSERT INTO MembershipPlans (PlanName, MaxSimultaneousRents, RentDurationDays, MembershipDurationDays) VALUES
('Basic', 3, 7, 30),
('Premium', 5, 7, 30);

-- Insert a default admin user
INSERT INTO Users (Username, Email, PasswordHash, PasswordSalt, FirstName, LastName, RoleID, IsActiveMembership)
SELECT 'admin', 'admin@novelity.com', 0x, 0x, 'System', 'Administrator', RoleID, 1
FROM Roles WHERE RoleName = 'Admin';
GO

-- First, delete the existing admin user (it has empty password hash/salt)
DELETE FROM Users WHERE Username = 'admin';

-- Then create a proper admin user with a real password
DECLARE @AdminRoleID INT = (SELECT RoleID FROM Roles WHERE RoleName = 'Admin');
DECLARE @PasswordSalt VARBINARY(256) = NEWID();
DECLARE @PasswordHash VARBINARY(256);

-- Hash the password 'admin123' (you can change this)
SELECT @PasswordHash = HASHBYTES('SHA2_512', 'admin123' + CAST(@PasswordSalt AS NVARCHAR(MAX)));

INSERT INTO Users (Username, Email, PasswordHash, PasswordSalt, FirstName, LastName, RoleID, IsActiveMembership)
VALUES ('admin', 'admin@novelity.com', @PasswordHash, @PasswordSalt, 'System', 'Administrator', @AdminRoleID, 1);

-- Add this after the Books table creation and before the Ratings table

-- Create Genres table
CREATE TABLE Genres (
    GenreID INT IDENTITY(1,1) PRIMARY KEY,
    GenreName NVARCHAR(100) NOT NULL UNIQUE,
    IsDeleted BIT DEFAULT 0
);
GO

-- First, drop the existing Genre column from Books table
ALTER TABLE Books DROP COLUMN Genre;
GO

-- Add GenreID as foreign key to Books table
ALTER TABLE Books 
ADD GenreID INT NULL,
    FOREIGN KEY (GenreID) REFERENCES Genres(GenreID);
GO

-- Insert the 20 genres you listed
INSERT INTO Genres (GenreName) VALUES
('Fantasy'),
('Science Fiction'),
('Mystery'),
('Thriller'),
('Horror'),
('Romance'),
('Historical Fiction'),
('Adventure'),
('Young Adult (YA)'),
('Children''s Literature'),
('Non-Fiction'),
('Biography / Autobiography'),
('Self-Help'),
('Poetry'),
('Classics'),
('Dystopian'),
('Graphic Novels / Comics'),
('Contemporary Fiction'),
('Crime Fiction'),
('Memoir');
GO

ALTER TABLE Genres
ADD IsDeleted BIT NOT NULL DEFAULT 0;

CREATE TABLE BookGenres (
    BookGenreID INT IDENTITY(1,1) PRIMARY KEY,
    BookID INT NOT NULL,
    GenreID INT NOT NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (BookID) REFERENCES Books(BookID),
    FOREIGN KEY (GenreID) REFERENCES Genres(GenreID),
    CONSTRAINT UniqueBookGenre UNIQUE (BookID, GenreID)
);

-- Remove the redundant Genre column from Books table (if it exists)
ALTER TABLE Books DROP COLUMN IF EXISTS Genre;

-- Remove the wrong GenreID column from Books table (we'll use junction table instead)
ALTER TABLE Books DROP COLUMN IF EXISTS GenreID;

-- Now ensure the BookGenres junction table is properly set up
-- Drop the existing BookGenres table if it has issues
IF EXISTS (SELECT * FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = 'BookGenres')
    DROP TABLE BookGenres;

-- Create the proper junction table for many-to-many relationship
CREATE TABLE BookGenres (
    BookGenreID INT IDENTITY(1,1) PRIMARY KEY,
    BookID INT NOT NULL,
    GenreID INT NOT NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (BookID) REFERENCES Books(BookID) ON DELETE CASCADE,
    FOREIGN KEY (GenreID) REFERENCES Genres(GenreID) ON DELETE CASCADE,
    CONSTRAINT UniqueBookGenre UNIQUE (BookID, GenreID) -- Prevents duplicate genre assignments
);
GO

-- Add ExtensionType to Rentals table to track if it's original or extended
ALTER TABLE Rentals ADD ExtensionType NVARCHAR(20) DEFAULT 'Original' CHECK (ExtensionType IN ('Original', 'Extended'));

-- Create ExtensionRequests table for extension approvals
CREATE TABLE ExtensionRequests (
    ExtensionRequestID INT IDENTITY(1,1) PRIMARY KEY,
    RentalID INT NOT NULL,
    RequestedExtensionDays INT NOT NULL DEFAULT 3,
    RequestReason NVARCHAR(500),
    RequestDate DATETIME DEFAULT GETDATE(),
    Status NVARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending', 'Approved', 'Rejected')),
    AdminRespondedBy INT NULL,
    ResponseDate DATETIME NULL,
    ResponseNotes NVARCHAR(500),
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (RentalID) REFERENCES Rentals(RentalID),
    FOREIGN KEY (AdminRespondedBy) REFERENCES Users(UserID)
);
GO

-- Create Penalties table for strike system
CREATE TABLE Penalties (
    PenaltyID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    RentalID INT NOT NULL,
    PenaltyType NVARCHAR(50) CHECK (PenaltyType IN ('LateReturn', 'LostBook', 'Damage')),
    PenaltyDate DATETIME DEFAULT GETDATE(),
    StrikePoints INT DEFAULT 1, -- Usually 1 strike per offense
    Description NVARCHAR(500),
    IsResolved BIT DEFAULT 0,
    ResolvedDate DATETIME NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (RentalID) REFERENCES Rentals(RentalID)
);
GO

-- Add UserStatus to Users table to track bans
ALTER TABLE Users ADD UserStatus NVARCHAR(20) DEFAULT 'Active' CHECK (UserStatus IN ('Active', 'Banned', 'Suspended'));
ALTER TABLE Users ADD BanEndDate DATETIME NULL;
ALTER TABLE Users ADD TotalStrikes INT DEFAULT 0;
ALTER TABLE Users ADD CanRequestExtensions BIT DEFAULT 1;
GO

-- Create index for better performance on penalty checks
CREATE INDEX idx_user_penalties ON Penalties(UserID, IsResolved);
GO