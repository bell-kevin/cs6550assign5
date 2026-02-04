-- Question 1
-- Ensure assignment 2 grades stay within 0..max_possible_grade (fallback to max_points if needed).
-- Supports submission.grade or submission.received_grade depending on schema.
create or replace function enforce_assignment2_grade_bounds()
returns trigger as $$
declare
  max_grade numeric;
  submitted_grade numeric;
begin
  if new.assignment_id = 2 then
    if exists (
      select 1
        from information_schema.columns
       where table_name = 'assignment'
         and column_name = 'max_possible_grade'
    ) then
      execute 'select max_possible_grade from assignment where assignment_id = $1'
        into max_grade
        using new.assignment_id;
    else
      select a.max_points
        into max_grade
        from assignment a
       where a.assignment_id = new.assignment_id;
    end if;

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
  end if;

  return new;
end;
$$ language plpgsql;

drop trigger if exists submission_assignment2_grade_bounds on submission;
create trigger submission_assignment2_grade_bounds
before insert or update on submission
for each row
execute function enforce_assignment2_grade_bounds();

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

  if to_regclass('\"StudentAssignment\"') is not null then
    execute 'delete from \"StudentAssignment\" where assignment_id = $1'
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
-- Trigger to maintain student.tot_cred based on course credits and passing grades.
create or replace function update_student_tot_cred()
returns trigger as $$
declare
  old_course_credits numeric;
  new_course_credits numeric;
  was_passing boolean := false;
  is_passing boolean := false;
begin
  if tg_op in ('INSERT', 'UPDATE') then
    select c.credits into new_course_credits
      from course c
     where c.course_id = new.course_id;

    is_passing := new.grade is not null and new.grade <> 'F';
  end if;

  if tg_op in ('UPDATE', 'DELETE') then
    select c.credits into old_course_credits
      from course c
     where c.course_id = old.course_id;

    was_passing := old.grade is not null and old.grade <> 'F';
  end if;

  if tg_op = 'INSERT' then
    if is_passing then
      update student
         set tot_cred = tot_cred + new_course_credits
       where id = new.id;
    end if;
    return new;
  end if;

  if tg_op = 'DELETE' then
    if was_passing then
      update student
         set tot_cred = tot_cred - old_course_credits
       where id = old.id;
    end if;
    return old;
  end if;

  if tg_op = 'UPDATE' then
    if was_passing and not is_passing then
      update student
         set tot_cred = tot_cred - old_course_credits
       where id = old.id;
    elsif not was_passing and is_passing then
      update student
         set tot_cred = tot_cred + new_course_credits
       where id = new.id;
    elsif was_passing and is_passing and old.course_id <> new.course_id then
      update student
         set tot_cred = tot_cred - old_course_credits
       where id = old.id;

      update student
         set tot_cred = tot_cred + new_course_credits
       where id = new.id;
    end if;
    return new;
  end if;

  return null;
end;
$$ language plpgsql;

drop trigger if exists takes_tot_cred_maint on takes;
create trigger takes_tot_cred_maint
after insert or update or delete on takes
for each row
execute function update_student_tot_cred();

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
