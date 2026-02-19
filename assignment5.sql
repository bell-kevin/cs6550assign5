-- Question 1
-- Ensure all submission grades stay within 0..max_possible_grade.
-- Supports submission.grade or submission.received_grade depending on schema.
create or replace function enforce_submission_grade_bounds()
returns trigger as $$
declare
  max_grade numeric;
  submitted_grade numeric;
begin
  select a.max_possible_grade
    into max_grade
    from assignment a
   where a.assignment_id = new.assignment_id;

  if max_grade is null then
    raise exception 'Assignment % not found.', new.assignment_id;
  end if;

  submitted_grade := (to_jsonb(new) ->> 'received_grade')::numeric;
  if submitted_grade is null then
    submitted_grade := (to_jsonb(new) ->> 'grade')::numeric;
  end if;

  if submitted_grade is not null
     and (submitted_grade < 0 or submitted_grade > max_grade) then
    raise exception 'Grade % is out of bounds [0, %] for assignment %.', submitted_grade, max_grade, new.assignment_id;
  end if;

  return new;
end;
$$ language plpgsql;

drop trigger if exists submission_grade_bounds on submission;
create trigger submission_grade_bounds
before insert or update on submission
for each row
execute function enforce_submission_grade_bounds();

-- Question 2
-- Strategy: remove StudentAssignment rows when an assignment is deleted.
-- Handles either student_assignment or StudentAssignment table names.
create or replace function cleanup_student_assignments_on_delete()
returns trigger as $$
begin
  if to_regclass('student_assignment') is not null then
    execute 'delete from student_assignment where assignment_id = $1'
      using old.assignment_id;
  end if;

  if to_regclass('"StudentAssignment"') is not null then
    execute 'delete from "StudentAssignment" where assignment_id = $1'
      using old.assignment_id;
  end if;

  return old;
end;
$$ language plpgsql;

drop trigger if exists assignment_cleanup_student_assignments on assignment;
create trigger assignment_cleanup_student_assignments
after delete on assignment
for each row
execute function cleanup_student_assignments_on_delete();

-- Question 3
-- Book (Section 5.5) trigger for maintaining student.tot_cred after inserting into takes.
create or replace function add_passing_course_credits_to_total()
returns trigger as $$
begin
  if new.grade is not null and new.grade <> 'F' then
    update student
       set tot_cred = tot_cred + (
         select c.credits
           from course c
          where c.course_id = new.course_id
       )
     where id = new.id;
  end if;

  return new;
end;
$$ language plpgsql;

drop trigger if exists takes_add_passing_credits on takes;
create trigger takes_add_passing_credits
after insert on takes
for each row
execute function add_passing_course_credits_to_total();

-- Question 4
-- Cursor-based salary adjustments by department budget.
create or replace procedure apply_department_budget_salary_cuts()
language plpgsql
as $$
declare
  dept_record record;
  dept_cursor cursor for
    select dept_name, budget from department;
begin
  open dept_cursor;
  loop
    fetch dept_cursor into dept_record;
    exit when not found;

    if dept_record.budget >= 100000 then
      update instructor
         set salary = salary * 0.95
       where dept_name = dept_record.dept_name;
    elsif dept_record.budget >= 80000 then
      update instructor
         set salary = salary * 0.98
       where dept_name = dept_record.dept_name;
    end if;
  end loop;
  close dept_cursor;
end;
$$;

-- Question 5
-- Pivot query for grade counts per student.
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
