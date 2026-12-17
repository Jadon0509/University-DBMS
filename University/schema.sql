-- Run once in a new database on MySQL 8.0.16 or newer.
CREATE TABLE classroom (
  building VARCHAR(80) NOT NULL, room_number VARCHAR(20) NOT NULL,
  capacity INT NOT NULL CHECK (capacity > 0), PRIMARY KEY(building,room_number)
);
CREATE TABLE department (
  dept_name VARCHAR(80) PRIMARY KEY, building VARCHAR(80) NOT NULL,
  budget DECIMAL(15,2) NOT NULL CHECK (budget >= 0)
);
CREATE TABLE course (
  course_id VARCHAR(30) PRIMARY KEY, title VARCHAR(150) NOT NULL,
  dept_name VARCHAR(80) NOT NULL, credits INT NOT NULL CHECK (credits >= 0),
  FOREIGN KEY (dept_name) REFERENCES department(dept_name)
);
CREATE TABLE instructor (
  ID VARCHAR(30) PRIMARY KEY, name VARCHAR(100) NOT NULL,
  dept_name VARCHAR(80) NOT NULL, salary DECIMAL(14,2) NOT NULL CHECK (salary >= 0),
  FOREIGN KEY (dept_name) REFERENCES department(dept_name)
);
CREATE TABLE student (
  ID VARCHAR(30) PRIMARY KEY, name VARCHAR(100) NOT NULL,
  dept_name VARCHAR(80) NOT NULL, tot_cred INT NOT NULL CHECK (tot_cred >= 0),
  FOREIGN KEY (dept_name) REFERENCES department(dept_name)
);
CREATE TABLE time_slot (
  time_slot_id VARCHAR(30) PRIMARY KEY, day VARCHAR(15) NOT NULL,
  start_hr INT NOT NULL CHECK (start_hr BETWEEN 0 AND 23),
  start_min INT NOT NULL CHECK (start_min BETWEEN 0 AND 59),
  end_hr INT NOT NULL CHECK (end_hr BETWEEN 0 AND 23),
  end_min INT NOT NULL CHECK (end_min BETWEEN 0 AND 59),
  CHECK (start_hr*60+start_min < end_hr*60+end_min)
);
CREATE TABLE section (
  course_id VARCHAR(30), sec_id VARCHAR(30), semester VARCHAR(20), year INT,
  building VARCHAR(80) NOT NULL, room_number VARCHAR(20) NOT NULL,
  time_slot_id VARCHAR(30) NOT NULL,
  PRIMARY KEY (course_id,sec_id,semester,year),
  FOREIGN KEY (course_id) REFERENCES course(course_id),
  FOREIGN KEY (building,room_number) REFERENCES classroom(building,room_number),
  FOREIGN KEY (time_slot_id) REFERENCES time_slot(time_slot_id)
);
CREATE TABLE teaches (
  ID VARCHAR(30), course_id VARCHAR(30), sec_id VARCHAR(30), semester VARCHAR(20), year INT,
  PRIMARY KEY(ID,course_id,sec_id,semester,year),
  FOREIGN KEY(ID) REFERENCES instructor(ID),
  FOREIGN KEY(course_id,sec_id,semester,year) REFERENCES section(course_id,sec_id,semester,year)
);
CREATE TABLE takes (
  ID VARCHAR(30), course_id VARCHAR(30), sec_id VARCHAR(30), semester VARCHAR(20), year INT,
  grade VARCHAR(8) NOT NULL, PRIMARY KEY(ID,course_id,sec_id,semester,year),
  FOREIGN KEY(ID) REFERENCES student(ID),
  FOREIGN KEY(course_id,sec_id,semester,year) REFERENCES section(course_id,sec_id,semester,year)
);
CREATE TABLE advisor (
  s_ID VARCHAR(30) PRIMARY KEY, i_ID VARCHAR(30) NOT NULL,
  FOREIGN KEY(s_ID) REFERENCES student(ID), FOREIGN KEY(i_ID) REFERENCES instructor(ID)
);
CREATE TABLE prereq (
  course_id VARCHAR(30), prereq_id VARCHAR(30), PRIMARY KEY(course_id,prereq_id),
  FOREIGN KEY(course_id) REFERENCES course(course_id),
  FOREIGN KEY(prereq_id) REFERENCES course(course_id)
);
