create table assignment
	(assignment_id		int,
	 assignment_title	varchar(200) not null,
	 due_date		timestamp,
	 assignment_description	varchar(1000) not null,
	 max_possible_grade	numeric(5,2),
	 submission_type	varchar(20),
	 course_id		varchar(8),
	 sec_id			varchar(8),
	 semester		varchar(6)
		check (semester in ('Fall', 'Winter', 'Spring', 'Summer')),
	 year			numeric(4,0) check (year > 1701 and year < 2100),
	 primary key (assignment_id),
	 check (char_length(assignment_title) > 0),
	 check (char_length(assignment_description) > 0),
	 check (max_possible_grade >= 0 and max_possible_grade <= 200),
	 check (submission_type in ('File Submission', 'Text Entry')),
	 foreign key (course_id, sec_id, semester, year)
		references section (course_id, sec_id, semester, year)
		on update cascade
		on delete cascade
	);

create table submission
	(submission_id		int,
	 received_grade	numeric(5,2),
	 submission_date	timestamp,
	 student_id		varchar(5),
	 assignment_id		int,
	 primary key (submission_id),
	 check (received_grade >= 0),
	 foreign key (student_id) references student (ID)
		on update cascade
		on delete cascade,
	 foreign key (assignment_id) references assignment (assignment_id)
		on update cascade
		on delete cascade
	);
