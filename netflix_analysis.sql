-- Table Creation

create table netflix (
						show_id	varchar(255),
						type varchar(255),
						title varchar(255),
						director varchar(255),
						casts varchar(1000),
						country varchar(255),
						date_added varchar(255),
						release_year int ,
						rating varchar(255),
						duration varchar(255),  
						listed_in varchar(255),
						description varchar(255)

					 );

-- All Details From Table Netflix

select * from netflix ;

-- Total shows

select count(*) as total_shows 
from netflix ;

-- Total countries

select count(distinct country) 
countries from netflix ;


-- Number of movies vs tv shows

select type,
count(*)
from netflix
group by type ;


--  Most common rating for movies and tv shows

select type, rating average_rating
from
	  (
		select type, rating, count(*),
		rank() over(partition by type order by count(*) desc ) rank
		from netflix
		group by type, rating
	  )
	  	as t1
where rank = 1 ;


-- Movies released in the year 2020

select * from netflix
where type = 'Movie'
	  and 
	  release_year = '2020' ;

-- Top 5 countries with most content on Netflix

select unnest(string_to_array(country,',')) country,
count(show_id) content from netflix
group by 1
order by 2 desc 
limit 5 ;

-- Longest Movies on Netflix


select * from netflix
where type = 'Movie'
	  and 
	  duration = (select max(duration) from netflix) ;
		

-- Content added in Last 5 years


select * from netflix 
where to_date(date_added, 'Month DD,YYYY') >= current_date - interval '5 years' ;


-- All Movies/TV Shows by Director 'Rajiv Chilaka'

select * from netflix
where director ILike '%Rajiv Chilaka%'
order by release_year ;

-- TV Shows with more than 5 Seasons


select * from netflix
where type = 'TV Show'
	  and
      split_part(duration,' ',1)::numeric > 5;



-- Number of Movies/TV Shows in each Genre


select  unnest(string_to_array(listed_in,',')) Genre ,
		count(*) total_count 
		from netflix 
		group by 1
		order by 2 desc ;


-- Top 5 Year With Highest Average content Release in India on Netflix


select  extract(year from to_date(date_added, 'Month DD, YYYY')) as year,
		count(*) content_per_year,
		round(count(*)::numeric / (select count(*) from netflix where country ilike 'india')::numeric*100,2) average_content_per_year
		from netflix
		where country ilike '%india%'
		group by 1 
		order by 2 desc 
		limit 5 ;


-- Movies with Documentry Genre


select * from netflix
	   where type = 'Movie'
	   and
	   listed_in ilike '%Documentaries%' ;



-- Movies/TV Shows without a Director

select * From netflix
where director is null ;
	   

-- Movies Salman Khan has acted in last 10 years


select * from netflix 
		where casts ilike '%salman khan%'
		and 
		release_year > extract (year from current_date) - 10 ;


-- Top 10 Actors appeared in Highest number of movies in India 

select 
		unnest(string_to_array(casts,',')) Actors,
		count(*) number_of_movies
		from netflix 	
		where country ilike '%india%'
		group by 1 
		order by 2 desc
		Limit 10 ;



-- Categorizing Description 


with t3
as (
select *, 
	case
		when 
			description ilike '%kill%'
			or 
			description ilike '%violence%'
			then 'Bad Content'
			else 'Good Content'
	end Category
from netflix 
    )
select Category,
	   count(*) tot_content
	   from t3
	   group by 1 ;

	  
