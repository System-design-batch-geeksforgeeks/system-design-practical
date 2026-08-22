-- Deterministic demo rows. Different partition keys hash to different tokens.
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('alice', 'alice@example.com', 'Alice A', 'Pune');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('bob', 'bob@example.com', 'Bob B', 'Mumbai');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('carol', 'carol@example.com', 'Carol C', 'Delhi');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('dave', 'dave@example.com', 'Dave D', 'Bengaluru');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('eve', 'eve@example.com', 'Eve E', 'Hyderabad');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('mallory', 'mallory@example.com', 'Mallory M', 'Chennai');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('trent', 'trent@example.com', 'Trent T', 'Kolkata');
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('victor', 'victor@example.com', 'Victor V', 'Jaipur');
