CREATE DATABASE miniProject_12;
USE miniProject_12;

-- 1.1 Bảng Users
CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 1.2 Bảng Posts
CREATE TABLE Posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- 1.3 Bảng Comments
CREATE TABLE Comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- 1.4 Bảng Friends
CREATE TABLE Friends (
    user_id INT,
    friend_id INT,
    status VARCHAR(20) CHECK (status IN ('pending', 'accepted')),
    PRIMARY KEY (user_id, friend_id),
    CHECK (user_id <> friend_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

-- 1.5 Bảng Likes
CREATE TABLE Likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES Posts(post_id) ON DELETE CASCADE
);

-- 2. VIEW – TRUY VẤN & PHÂN QUYỀN

-- REQ-01
CREATE VIEW vw_UserInfo AS
	SELECT user_id, username, email, created_at FROM Users;

-- REQ-02
CREATE VIEW vw_PostStatistics AS
	SELECT p.post_id, p.content AS post_content, u.username AS author, 
	COUNT(DISTINCT l.user_id) AS total_likes, COUNT(DISTINCT c.comment_id) AS total_comments
	FROM Posts p
	LEFT JOIN Users u ON p.user_id = u.user_id
	LEFT JOIN Likes l ON p.post_id = l.post_id
	LEFT JOIN Comments c ON p.post_id = c.post_id
	GROUP BY p.post_id, p.content, u.username;

-- REQ-03
DELIMITER //
CREATE PROCEDURE sp_RegisterUser (
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    IF EXISTS (SELECT 1 FROM Users WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Email đã được sử dụng';
    ELSE
        INSERT INTO Users (username, password, email)
        VALUES (p_username, p_password, p_email);
    END IF;
END //
DELIMITER ;

-- REQ-04
DELIMITER //
CREATE PROCEDURE sp_CreatePost (
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_post_id INT
)
BEGIN
    INSERT INTO Posts (user_id, content)
    VALUES (p_user_id, p_content);
    SET p_post_id = LAST_INSERT_ID();
END //
DELIMITER ;

-- REQ-05
DELIMITER //
CREATE PROCEDURE sp_GetFriends (
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.username, u.email FROM Friends f
		JOIN Users u ON f.friend_id = u.user_id
		WHERE f.user_id = p_user_id
		AND f.status = 'accepted'
		LIMIT p_limit OFFSET p_offset;
END //
DELIMITER ;

-- 4. INDEX – TỐI ƯU HIỆU NĂNG
CREATE INDEX idx_post_created_at ON Posts(created_at);




    