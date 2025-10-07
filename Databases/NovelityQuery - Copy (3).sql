CREATE DATABASE Novelity;
GO

USE Novelity;
GO

-- Table for storing user roles (Customer, Admin)
CREATE TABLE Roles (
    RoleID INT IDENTITY(1,1) PRIMARY KEY,
    RoleName NVARCHAR(50) NOT NULL UNIQUE,
    IsDeleted BIT DEFAULT 0
);
GO

-- Table for storing membership plans (Basic, Premium)
CREATE TABLE MembershipPlans (
    PlanID INT IDENTITY(1,1) PRIMARY KEY,
    PlanName NVARCHAR(100) NOT NULL UNIQUE,
    MaxSimultaneousRents INT NOT NULL,
    RentDurationDays INT NOT NULL DEFAULT 7,
    MembershipDurationDays INT NOT NULL DEFAULT 30,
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
    PlanID INT NULL,
    MembershipStartDate DATETIME NULL,
    MembershipEndDate DATETIME NULL,
    IsActiveMembership BIT DEFAULT 0,
    UserStatus NVARCHAR(20) DEFAULT 'Active' CHECK (UserStatus IN ('Active', 'Banned', 'Suspended')),
    BanEndDate DATETIME NULL,
    TotalStrikes INT DEFAULT 0,
    CanRequestExtensions BIT DEFAULT 1,
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE(),
    FOREIGN KEY (RoleID) REFERENCES Roles(RoleID),
    FOREIGN KEY (PlanID) REFERENCES MembershipPlans(PlanID)
);
GO

CREATE INDEX idx_membership_end ON Users(MembershipEndDate, IsActiveMembership);
GO

-- Table for storing genres
CREATE TABLE Genres (
    GenreID INT IDENTITY(1,1) PRIMARY KEY,
    GenreName NVARCHAR(100) NOT NULL UNIQUE,
    IsDeleted BIT DEFAULT 0
);
GO

-- Table for storing book details
CREATE TABLE Books (
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    Title NVARCHAR(255) NOT NULL,
    Author NVARCHAR(255) NOT NULL,
    Publisher NVARCHAR(255),
    ReleaseDate DATE,
    Description NVARCHAR(MAX),
    CoverImageFileName NVARCHAR(255) NULL,
    AverageRating DECIMAL(3, 2) DEFAULT NULL,
    TotalQuantity INT DEFAULT 1 NOT NULL,
    AvailableQuantity INT DEFAULT 1 NOT NULL,
    IsDeleted BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);
GO

-- Junction table for books and genres (many-to-many relationship)
CREATE TABLE BookGenres (
    BookGenreID INT IDENTITY(1,1) PRIMARY KEY,
    BookID INT NOT NULL,
    GenreID INT NOT NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (BookID) REFERENCES Books(BookID) ON DELETE CASCADE,
    FOREIGN KEY (GenreID) REFERENCES Genres(GenreID) ON DELETE CASCADE,
    CONSTRAINT UniqueBookGenre UNIQUE (BookID, GenreID)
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
    ExtensionType NVARCHAR(20) DEFAULT 'Original' CHECK (ExtensionType IN ('Original', 'Extended')),
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);
GO

CREATE INDEX idx_user_rentals ON Rentals(UserID, DateReturned);
CREATE INDEX idx_rental_dates ON Rentals(DateRented, DateDue);
GO

-- Table for extension requests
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

-- Table for penalties and strikes
CREATE TABLE Penalties (
    PenaltyID INT IDENTITY(1,1) PRIMARY KEY,
    UserID INT NOT NULL,
    RentalID INT NOT NULL,
    PenaltyType NVARCHAR(50) CHECK (PenaltyType IN ('LateReturn', 'LostBook', 'Damage')),
    PenaltyDate DATETIME DEFAULT GETDATE(),
    StrikePoints INT DEFAULT 1,
    Description NVARCHAR(500),
    IsResolved BIT DEFAULT 0,
    ResolvedDate DATETIME NULL,
    IsDeleted BIT DEFAULT 0,
    FOREIGN KEY (UserID) REFERENCES Users(UserID),
    FOREIGN KEY (RentalID) REFERENCES Rentals(RentalID)
);
GO

CREATE INDEX idx_user_penalties ON Penalties(UserID, IsResolved);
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

-- Create default admin user
DECLARE @AdminRoleID INT = (SELECT RoleID FROM Roles WHERE RoleName = 'Admin');
DECLARE @PasswordSalt VARBINARY(256) = NEWID();
DECLARE @PasswordHash VARBINARY(256);

SELECT @PasswordHash = HASHBYTES('SHA2_512', 'admin123' + CAST(@PasswordSalt AS NVARCHAR(MAX)));

INSERT INTO Users (Username, Email, PasswordHash, PasswordSalt, FirstName, LastName, RoleID, IsActiveMembership)
VALUES ('admin', 'admin@novelity.com', @PasswordHash, @PasswordSalt, 'System', 'Administrator', @AdminRoleID, 1);
GO

-- Find users whose membership expired but are in grace period (for reminders)
SELECT * FROM Users 
WHERE SubscriptionStatus = 'GracePeriod' 
AND GracePeriodEndDate > GETDATE();

-- Find users with failed auto-renewals (for admin alerts)
SELECT * FROM Users 
WHERE AutoRenewal = 1 
AND SubscriptionStatus = 'Expired'
AND IsPaymentOverdue = 1;

-- Process auto-renewals (run this daily via scheduled task)
UPDATE Users 
SET NextPaymentDate = DATEADD(DAY, -1, MembershipEndDate) -- Charge 1 day before expiry
WHERE AutoRenewal = 1 
AND SubscriptionStatus = 'Active'
AND NextPaymentDate <= GETDATE();

-- Add these columns to the Users table
ALTER TABLE Users ADD 
    AutoRenewal BIT DEFAULT 1, -- 1 = Automatic renewal enabled, 0 = Manual renewal
    SubscriptionStatus NVARCHAR(20) DEFAULT 'Active' CHECK (SubscriptionStatus IN ('Active', 'Expired', 'GracePeriod', 'Cancelled')),
    LastPaymentDate DATETIME NULL,
    NextPaymentDate DATETIME NULL, -- Calculated based on MembershipEndDate
    GracePeriodEndDate DATETIME NULL, -- 7 days after membership ends for late payments
    IsPaymentOverdue BIT DEFAULT 0;
GO