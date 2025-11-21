-- Important Instructions : 

-- psql -U postgres -W
--Enter you password :  

-- This file can be executed by writing following command in cmd : \i 'D:\\skiller\\skiller.sql'   
-- Use single quote in the above command to avoid getting error of "Permission Denied"

-- Connecting to Heroku DB : Run the below command
-- psql -h ec2-3-216-40-16.compute-1.amazonaws.com -d dajt1r5vkqkqjf -U gslkpsidxrywwy -W
-- Then enter password (`0aff7df308d5eff8521c792d419e9d15be29f4696b7bf54e3670c514fc25181c`)

--App URL : https://codeilm-skiller.herokuapp.com/graphql

-- 1. Creating extension for ltree to work with Hierarchical data
-- LTtree Reference docs [https://www.postgresql.org/docs/current/ltree.html]
CREATE EXTENSION IF NOT EXISTS "ltree";

-- 2. Creating Hierarchy table (Tip : Use PascalCase when naming a table and use singular name)
DROP TABLE IF EXISTS hierarchy;
CREATE TABLE hierarchy (id SERIAL PRIMARY KEY, path LTREE NOT NULL);


-- 3. Dumping hierarchy table (Tip : Use camelCase when naming a column)
INSERT INTO hierarchy (path) VALUES    
('AIKTC'),
('AIKTC.Engineering'),
('AIKTC.Pharmacy'),
('AIKTC.Architecture'),
('AIKTC.Engineering.Computer'),
('AIKTC.Engineering.Mechanical'),
('AIKTC.Engineering.Civil'),
('AIKTC.Engineering.EXTC'),
('AIKTC.Pharmacy.FY'),
('AIKTC.Pharmacy.SY'),
('AIKTC.Pharmacy.TY'),
('AIKTC.Pharmacy.Final'),
('AIKTC.Architecture.FY'),
('AIKTC.Architecture.SY'),
('AIKTC.Architecture.TY'),
('AIKTC.Architecture.Fourth_Year'),
('AIKTC.Architecture.Fifth_Year'),
('AIKTC.Engineering.Computer.FE'),
('AIKTC.Engineering.Computer.SE'),
('AIKTC.Engineering.Computer.TE'),
('AIKTC.Engineering.Computer.BE'),
('AIKTC.Engineering.Mechanical.FE'),
('AIKTC.Engineering.Mechanical.SE'),
('AIKTC.Engineering.Mechanical.TE'),
('AIKTC.Engineering.Mechanical.BE'),
('AIKTC.Engineering.Civil.FE'),
('AIKTC.Engineering.Civil.SE'),
('AIKTC.Engineering.Civil.TE'),
('AIKTC.Engineering.Civil.BE'),
('AIKTC.Engineering.EXTC.FE'),
('AIKTC.Engineering.EXTC.SE'),
('AIKTC.Engineering.EXTC.TE'),
('AIKTC.Engineering.EXTC.BE');

-- 4. Creating GiST index on 'path' column of hierarchy table 
CREATE INDEX path_gist_idx ON hierarchy USING GIST (path);

-- 5. Creating uuid-ossp extension for using uuid
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create Table Role
DROP TABLE IF EXISTS role;
CREATE TABLE role(
    id INT PRIMARY KEY,
    name VARCHAR(20) NOT NULL
);

-- Dumping Role Table
INSERT INTO role(id,name) VALUES (1,'Admin'), (2, 'Professtor'),(3, 'Alumni'),(4, 'Student');

-- 6. Create People table
-- belongs_to means the person belongs to which class or branch or department
-- This table is not having Referential Integrity with hierarchy table
DROP TABLE IF EXISTS people; 
CREATE TABLE people(
id UUID PRIMARY KEY,
first_name VARCHAR(50) NOT NULL,
last_name VARCHAR(50) NOT NULL,
phone CHAR(10) NOT NULL UNIQUE,
password CHAR(60) NOT NULL,
role INT NOT NULL REFERENCES role(id),
belongs_to INTEGER ARRAY,
created_at TIMESTAMP NOT NULL DEFAULT NOW(),
updated_at TIMESTAMP
);

-- 6. Dumping People table
-- Actual Password : Israr : isro, Meraj : nata, Arman : sata, Daood : my, Tabban : good 
INSERT INTO people (id, first_name, last_name, phone, password, role,belongs_to) VALUES 
(uuid_generate_v4(),'israr','khan','7900073052','$2b$12$/D1bznTpFPOBEfUwuMhjQ.G0TcL4GUge72VPmXNBAmngl1aSsbMDG',4,ARRAY[3,4]), 
(uuid_generate_v4(),'meraj','khan','7900073053','$2b$12$gfG/nCpwNbyjyzNC/X34wegyOKyCo3jizrrmwrGAiYazUDM3DOAC2',2,ARRAY[3,4]),
(uuid_generate_v4(),'arman','shaikh','7900073054','$2b$12$r8kKVUOoaaGbwIQbg4Fo4OYVyzsmWaIWtsyqAZo3thv0zoafD0Elu',1,ARRAY[3,4]),
(uuid_generate_v4(),'dawood','khan','7900073055','$2b$12$V954k9WhHEXwXwJcicpp/.cUXM/nWSSNOyhwPiJHd2JOsxuOOSEFW',3,ARRAY[3]),
(uuid_generate_v4(),'Tabban','Patel','7900073056','$2b$12$DpgDU187h0j1c6Eb4Wax1OyI/HXi/j6cysXhk2pVH8WM9I8VoqeNK',4,ARRAY[3,4]);

-- 7. Create Session Table
-- CURRENT_DATE + 90 is similar to DateTime.now().add(Duration(days : 90)) in Dart
DROP TABLE IF EXISTS session;
CREATE TABLE session (
user_id UUID PRIMARY KEY REFERENCES people(id),
token CHAR(60) NOT NULL,
expiry_date DATE NOT NULL DEFAULT CURRENT_DATE+90
);

-- NOTE : use UPSERT Query as mentioned below to avoid the Primary Key violation in Session Table
-- Dumping into Session Table
INSERT INTO Session (userId,token) VALUES ('a9b1eec0-aad7-4382-8c22-aef7b56fbef0','$2b$12$V954k9WhHEXwXwJcicpp/.cUXM/nWSSNOyhwPiJHd2JOsxuOOSEFW')
ON CONFLICT (userId) DO UPDATE SET token = Session.token;

-- 8. Create Post Table
DROP TABLE IF EXISTS post;
CREATE TABLE post (
    id BIGSERIAL PRIMARY KEY,
    user_id UUID REFERENCES people(id) NOT NULL,
    image_url VARCHAR(100),
    title VARCHAR(100) NOT NULL,
    description VARCHAR(1000) NOT NULL,
    for_whom INTEGER ARRAY NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP
);

-- Dumping into post table
INSERT INTO post (user_id,image_url,title,description, for_whom) VALUES
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1001/300/200','How to start learning Dart ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1005/300/200','How to start learning Flutter ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1011/300/200','How to Create Best Building ?','Start the programming basics first',ARRAY[4]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1012/300/200','How to start learning GraphQL ?','Start the API basics first',ARRAY[20,21]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1025/300/200','How to start learning gRPC ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1027/300/200','How to start learning Kotlin ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1036/300/200','How to start learning REST Achitecture ?','Start the HTTP verbs basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1039/300/200','How to start learning AWS ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1044/300/200','How to start learning GCP ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1021/300/200','How to start learning Strawberry ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1031/300/200','How to start learning Python ?','Start the OOP basics first',ARRAY[18,19]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1041/300/200','How to start learning FastAPI ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1056/300/200','How to start learning Chime ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1061/300/200','How to start learning Testing ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1071/300/200','How to start learning Flutter ?','Start the programming basics first',ARRAY[5]),
('4591f203-09bf-4f81-8ee3-a1fa9aa53cda','https://picsum.photos/id/1086/300/200','How to start learning Integrated ?','Start the programming basics first',ARRAY[5]);


-- To fetch post for particular value
-- select * from post where 6 = any(for_whom);
-- select * from post where 6 = any(for_whom) or 3 = any(for_whom);

  
-- 9. Create Comment Table
-- It is a  self referential Table
DROP TABLE IF EXISTS comment;
CREATE TABLE comment(
    id BIGSERIAL PRIMARY KEY,
    response_to BIGINT REFERENCES comment(id),
    post_id BIGINT NOT NULL REFERENCES post(id),
    user_id UUID NOT NULL REFERENCES people(id),
    message VARCHAR(250),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP
);

-- Dumping into comment table
INSERT INTO comment (response_to,post_id,user_id,message) VALUES
(NULL,31,'4591f203-09bf-4f81-8ee3-a1fa9aa53cda','Direct message');


-- 12. Creating Like table
DROP TABLE IF EXISTS "like";
CREATE TABLE "like"(
    post_id BIGINT REFERENCES post(id),
    user_id UUID NOT NULL REFERENCES people(id),
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

-- 11. Create table report (For reporting inappropriate post)
DROP TABLE IF EXISTS report;
CREATE TABLE report (
        post_id BIGINT REFERENCES post(id),
        user_id UUID NOT NULL REFERENCES people(id),
        reason VARCHAR(250) NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT NOW()
);






