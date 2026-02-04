-- Question 1: grade bounds trigger.
delete from submission where assignment_id = 2;
delete from assignment where assignment_id = 2;

insert into assignment (
  assignment_id,
  assignment_title,
  due_date,
  assignment_description,
  max_possible_grade,
  submission_type,
  course_id,
  sec_id,
  semester,
  year
) values (
  2,
  'Module 2 Assignment',
  timestamp '2026-02-01 23:59:59',
  'Assignment 2 test record',
  100,
  'File Submission',
  'CS-101',
  '1',
  'Fall',
  2017
);

do $$
begin
  begin
    insert into submission (
      submission_id,
      received_grade,
      submission_date,
      student_id,
      assignment_id
    ) values (
      2001,
      150,
      timestamp '2026-02-02 10:00:00',
      '00128',
      2
    );
  exception
    when others then
      raise notice 'Q1 expected failure: %', sqlerrm;
  end;
end;
$$;

insert into submission (
  submission_id,
  received_grade,
  submission_date,
  student_id,
  assignment_id
) values (
  2002,
  95,
  timestamp '2026-02-02 11:00:00',
  '00128',
  2
);

-- Question 2: delete assignment cleans student_assignment table.
drop table if exists student_assignment;
create table student_assignment (
  student_id varchar(5),
  assignment_id int
);
insert into student_assignment (student_id, assignment_id) values ('00128', 2);
select count(*) as student_assignment_before from student_assignment where assignment_id = 2;
delete from assignment where assignment_id = 2;
select count(*) as student_assignment_after from student_assignment where assignment_id = 2;

-- Question 3: tot_cred maintenance trigger.
begin;
select id, tot_cred as tot_cred_before
  from student
 where id = '00128';

update takes
   set grade = 'F'
 where id = '00128'
   and course_id = 'CS-101'
   and sec_id = '1'
   and semester = 'Fall'
   and year = 2017;

select id, tot_cred as tot_cred_after_fail
  from student
 where id = '00128';
rollback;

-- Question 4: cursor-based salary adjustments.
begin;
select id, dept_name, salary as salary_before
  from instructor
 where id = '10101';

call apply_department_budget_salary_cuts();

select id, dept_name, salary as salary_after
  from instructor
 where id = '10101';
rollback;

-- Question 5: pivot query.
select s.id,
       count(case when t.grade = 'A' then 1 end)  as "A",
       count(case when t.grade = 'A-' then 1 end) as "A-",
       count(case when t.grade = 'B+' then 1 end) as "B+",
       count(case when t.grade = 'B' then 1 end)  as "B",
       count(case when t.grade = 'B-' then 1 end) as "B-"
  from student s
  left join takes t
    on s.id = t.id
 group by s.id
 order by s.id;
