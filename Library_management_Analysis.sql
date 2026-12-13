-- Project : Library Management & Book Borrowing Analysis

-- Project Execution :-
-- Database Created 
-- Table  Creation

-- Creating members table

drop table if exists members;
create table if not exists members(
	member_id int primary key,
	member_name varchar(50) not null,
	city varchar(50),
	membership_date date
);

select * from members;     -- table structure completed

-- Copying data to the table(members)
select * from members;     -- data pulled successfully.(100 records)

-- Creating book table

drop table if exists books;
create table if not exists books(
	book_id int primary key,
	book_title varchar(100) not null,
	author varchar(50),
	category varchar(30),
	price numeric (10,2)
);
select * from books;     -- table structure completed

-- Copying data to the table(books)
select * from books;     -- data pulled successfully.(50 records)

-- Creating borrowing table

drop table if exists borrowings;
create table if not exists borrowings(
	borrowing_id int primary key,
	member_id int,
	book_id int,
	borrow_date date,
	return_date date,
	status varchar(50),
	constraint fk_borrowing_member foreign key (member_id)
	references members(member_id),
	constraint fk_borrowing_book foreign key(book_id)
	references books(book_id)
);

select * from borrowings;       -- table structure completed as well as relationship built using Pk & fk.


-- Copying data to the table(books)
select * from borrowings;     -- data pulled successfully.(300 records)

------------------------------------------------------------------------------------
------------------------------------------------------------------------------------
-- Basic Anlysis

select count(*) as Total_Records from books;        -- 50

select count(*) as Total_Records from members;      -- 100

select count(*) as Total_Records from borrowings;   -- 300

select * from books
where price = 0;

select * from borrowings
where return_date < borrow_date;

select * from borrowings
where status not in ('Borrowed' , 'Returned');

-- Relationship

select br.* from borrowings br
left join members m
on br.member_id = m.member_id


select m.member_name , br.borrowing_id
from members m
inner join borrowings br
on m.member_id = br.member_id;

select m.member_name , m.member_id from members m
left join borrowings br
on br.member_id = m.member_id
where br.borrowing_id is null;

-- Joining all tables

select m.member_name,b.book_title,br.borrow_date,br.status
from borrowings br
inner join members m on m.member_id = br.member_id
inner join books b on br.book_id = b.book_id;

---------------------------------------------------------
---------------------------------------------------------

-- 20 Business Questions
-- Q1.Show all Members

select * from members;

-- Q2.Show all books

select * from books;

-- Q3. Display all borrowing analysis

select * from borrowings;


-- Q4. Find the total number of  members

select count(*)as count_of_member from members;

-- Q5. Find the total number of books

select count(*) as Total_books from books;

-- Q6. Dislay member name and borrowing id

select m.member_name,br.borrowing_id from members m
inner join borrowings br
on m.member_id = br.member_id;

-- Q7. Display member name bookid and borrow date

select m.member_name,br.book_id ,br.borrow_date 
from members m
inner join borrowings br
on m.member_id = br.member_id;

-- Q8. Display member name and book title

-- note: Books and members table arent connected , so we need to connenct all three tables

select m.member_name,b.book_title 
from members m
inner join borrowings br
on m.member_id = br.member_id
inner join books b
on b.book_id = br.book_id;

-- Q9. Display complete borrowing information

select br.borrowing_id,m.member_name,b.book_title,b.author,
	   br.borrow_date ,br.return_date,br.status
from borrowings br 
inner join members m 
on br.member_id = m.member_id
inner join books b
on b.book_id = br.book_id;

-- Q10. Find all books currently borrowed

select m.member_name,b.book_title,br.borrow_date, br.status
from borrowings br
inner join members m 
on m.member_id = br.member_id
inner join books b
on b.book_id = br.book_id
where br.status = 'Borrowed';

-- Q11. Find all books borrowed by a particular member.
-- Note : Assuming the name of borrower is known

select m.member_name,b.book_title,br.borrow_date, br.status
from borrowings br
inner join members m 
on m.member_id = br.member_id
inner join books b
on b.book_id = br.book_id
where m.member_name = 'Kavya Reddy';

-- second case ,where only part of name is known.

select m.member_name,b.book_title,br.borrow_date, br.status
from borrowings br
inner join members m 
on m.member_id = br.member_id
inner join books b
on b.book_id = br.book_id
where m.member_name like '%Sharma%';

-- Q12. Find technology books that have been borrowed

select m.member_name, b.book_title, br.borrow_date,br.status
from borrowings br
inner join members m 
on m.member_id = br.member_id
inner join books b
on b.book_id = br.book_id
where b.category = 'Technology' and br.status ='Borrowed';

-- Q13. Find how many books each members has borrowed

select m.member_id,m.member_name,count (br.borrowing_id) as Books_borrowed
from members m
inner join borrowings br
on m.member_id = br.member_id
group by m.member_id,m.member_name
order by Books_borrowed desc;

-- Q14. Find the top 5 members who borrowed the most books

select m.member_id,m.member_name,count (br.borrowing_id) as Books_borrowed
from members m
inner join borrowings br
on m.member_id = br.member_id
group by m.member_id,m.member_name
order by Books_borrowed desc
limit 5;


-- Q15. Find the most borrowed book

select b.book_id , b.book_title, count(br.borrowing_id) as Times_Borrowed
from books b
inner join borrowings br
on b.book_id = br.book_id
group by b.book_id , b.book_title 
order by Times_Borrowed desc;

-- Q16. find the number of borrowings by category

select  b.category, count(br.borrowing_id) as Total_Borrowings
from books b
inner join borrowings br
on b.book_id = br.book_id
group by b.category
order by Total_Borrowings desc;

-- Q17. Find member who have never borrowed a book
-- note : Here i will use Left-Anti Join

select m.member_id, m.member_name from members m
left join borrowings br
on m.member_id = br.member_id
where br.borrowing_id is null;

-- Q18. Find the books that have never been borrowed
-- Again i will use  Left-Anti Join

select b.book_id, b.book_title from books b
left join borrowings br
on b.book_id = br.book_id
where br.borrowing_id is null;

-- Q19. Find The Most popular book category

select  b.category, count(br.borrowing_id) as Total_Borrowings
from books b
inner join borrowings br
on b.book_id = br.book_id
group by b.category
order by Total_Borrowings desc
limit 1;

-- Q20. Create  a complete library borrowing summary

select
count(distinct member_id) as Active_Members,
count(distinct borrowing_id) as Total_Borrowings,
count(distinct book_id) as Books_Borrowed,
count(distinct case when status = 'Borrowed' then borrowing_id end) as Currently_Borrowed,
count(distinct case when status = 'Returned' then borrowing_id end) as Books_Returned
from Borrowings;

-----------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------------



























