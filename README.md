<a name="readme-top"></a>

# 

Advanced Database Implementation 2

Purpose

Apply cursor, triggers and pivot tables.

 Goals

   
Implement cursor
    
Implement triggers
    
Implement pivot tables 

Requirements

Question 1 (20): 

For assignment 2, ensure that the grade is between 0 and max_possible_grade using a trigger. (Note: Max_possible_grade is part of assignment table. While grade is part of submission table. )

Question 2 (20) : 

For assignment 2, define a strategy for handling the situation when an assignment is deleted from the system. What would you do the corresponding entries in StudentAssignment associative table? Implement the strategy using trigger (instead of a referential integrity constraint). 

Question 3 (20): 

Trigger: 5.5 of the book. 

Question 4 (20): 

Use cursor to achieve the following. 

The cursor will go through all the departments. If the department budget is greater than or equal to 100000, each instructor in that department will get 5% salary cut. If the budget is between 80K and 100K, each instructor in that department will get 2% salary cut. 

Question 5 (20):

Consider the following group by qurey:

select student.ID, grade, count(course.course_id) as NoOfCourses from student
inner join takes on student.ID = takes.ID
inner join course on course.course_id = takes.course_id

group by student.ID,grade

This represents how many times or for how many courses a student received a particular grade. 

Based on this query, write a pivot query that will generate the following results. 

The bolded line represents that student with id 12345 received A in three classes. 

ID    A    A-    B+    B    B-

00128    1    1    0    0    0

12345    3    0    0    0    0

19991    0    0    0    1    0

23121    0    0    0    0    0

44553    0    0    0    0    1

45678    0    0    1    1    0

54321    0    1    1    0    0

55739    0    1    0    0    0

76543    2    0    0    0    0

76653    0    0    0    0    0

98765    0    0    0    1    0

98988    1    0    0    0    0

Additional Instructions


Submit answers to all questions in a single file assignment5.sql. 

It is Assignment 2. You need to consider the new requirements and implement them in addition to what you implemented as part of assignment 2. 
You can use the existing scripts that you developed as part of assignment 2. 

Arpit

On Tue, Feb 3, 2026 at 2:07 PM Kevin Bell <kevinbell4@mail.weber.edu> wrote:

    Hi Dr Arpit Christi,

    For CS 6550 Assignment 5, when you say "assignment 2" do you mean the assignment2.sql?

    Thanks,
    Kevin Bell



<p align="right"><a href="#readme-top">back to top</a></p>
