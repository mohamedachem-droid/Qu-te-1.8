-- 1/ Affiche les trois films les plus populaires

SELECT m.original_title, m.popularity 
FROM movies m 
Order by  m.popularity  DESC
LIMIT 3; 


-- 2/  Affiche les noms des réalisateurs et le nombre de films réalisés par chacun d'eux


select d.name , COUNT(m.original_title) AS NOMBRE_DE_FILM_REALISE
from directors d
Join movies m 
ON d.id = m.director_id 
Group By d.name 
order by COUNT(m.original_title) DESC  ;


--3/  Lister les 5 réalisateurs ayant réalisé le plus de profit au cours de leur carrière

select SUM(m.revenue - m.budget  ) AS PROFIT, d.name
from directors d
Join movies m 
ON d.id = m.director_id 
Group By d.name 
order by PROFIT  DESC  
LIMIT 5;

 --4/ Calculez le nombre de films par réalisateur avec un score de popularité inférieur à 10, puis déterminez la note moyenne de ces films.


SELECT d.name AS directors_name ,count(m.original_title) AS Rank ,AVG(vote_average) AS average_note
FROM directors d 
jOIN movies m 
ON d.id = m.director_id
where m.popularity  < 10
group by d.name 
Order by rank DESC;


--5/ Créez une VIEW pour les réalisatrices, répertoriant leurs films et le nombre de votants par film. 
--Ensuite, classez les réalisatrices par le nombre de films ayant plus de 1000 votes.


create view classement_femmes_1 AS 

SELECT d.name, m.original_title, m.vote_count
FROM directors d 
JOIN movies m
ON d.id = m.director_id 
Where  d.gender = 1; 

select * from classement_femmes_1; 



Select c.name, COUNT(c.original_title) as numbers_of_movies
From  classement_femmes_1 c
where  c.vote_count > 1000 
group by c.name
order by numbers_of_movies DESC;



-- 6/ Listez les 3 meilleurs films par réalisateur avec une note supérieure à 8, 
-- sortis après 2000, classés par note moyenne.




select name, original_title, vote_average, RANKING 
FROM (SELECT d2.name, m2.original_title, m2.vote_average,  
		RANK() OVER( PARTITION BY d2.name
		ORDER BY m2.vote_average DESC )AS RANKING 
			
		FROM directors d2
		JOIN movies m2
		ON d2.id = m2.director_id 
		WHERE m2.vote_average > 8 AND m2.release_date > '2000-01-01') AS T
		
WHERE RANKING <= 3
ORDER BY name, vote_average DESC;



--7/ Pour chaque film ayant plus de 1000 votants, il faut afficher le film précédent du même réalisateur, ainsi que sa note et sa date de sortie. 
--Il est également nécessaire de créer une colonne indiquant la différence de vote_average entre le film actuel et le film précédent. 
--Enfin, les résultats doivent être triés en fonction de la plus grande progression entre le film précédent et le film actuel.


select name, original_title, vote_average, release_date, T.previous_movie, T.previous_date, T.previous_score, T.diff_score 
FROM (SELECT d2.name, m2.original_title, m2.vote_average,m2.release_date,
		LAG(original_title) OVER(PARTITION BY d2.name order by m2.release_date ) AS previous_movie,
		LAG(release_date) OVER(PARTITION BY d2.name order by m2.release_date ) AS previous_date ,
		LAG(vote_average) OVER (PARTITION BY d2.name order by m2.release_date ) AS previous_score,		
		vote_average - LAG(vote_average) OVER (PARTITION BY d2.name order by m2.release_date ) AS diff_score
		
		FROM directors d2
		JOIN movies m2
		ON d2.id = m2.director_id 
		WHERE vote_count > 1000 )AS T		
		
ORDER BY T.diff_score DESC ;



-- 8/Il est possible de créer des colonnes catégorielles. Par exemple, vous pouvez créer une colonne à partir de plusieurs conditions en utilisant les clauses 
-- CASE et WHEN. 

--  🤔 Pour chaque film, nous aimerions ajouter une information supplémentaire (donc une colonne supplémentaire). 
-- Vous allez créer plusieurs intervalles : [$1 - $100 , $100 - $10k , $10k - $100k , $100k - $1M , $1M - $100M , $100M - $250M , > $250M] 
-- En plus de cette information, vous afficherez pour chaque film : le nom du réalisateur, le titre du film et le budget.


SELECT * 
FROM(
	SELECT d.name, m.original_title, m.budget,

CASE 
	
	
	WHEN m.budget >= 1 AND m.budget <= 100         THEN '1$ - 100$'
	WHEN m.budget > 100 AND m.budget <= 10000      THEN '100$ - 10K$'
	WHEN m.budget > 10000 AND m.budget <= 100000     THEN '10K$ - 100K$'
	WHEN m.budget > 100000 AND m.budget <= 1000000   THEN '100K$ - 1M$'
	WHEN m.budget > 1000000 AND m.budget <= 100000000 THEN '1M$ - 100M$'
	WHEN m.budget > 100000000 AND m.budget <= 250000000 THEN '100M$ - 250M$'
	WHEN m.budget > 250000000 THEN '>250M$'
	
	ELSE 'NULL'
	
END AS Budget_Bucket_$

FROM directors d 
JOIN movies m 
ON d.id = m.director_id ) AS T

ORDER BY Budget DESC ;


-- 9/ Pour chaque film, le nom du réalisateur, le titre du film, le nombre de votants et le genre. 
-- De plus, il doit y avoir une colonne qui contient le nombre maximal de votants pour un film dont le réalisateur appartient au genre masculin ou féminin.


SELECT T.name, T.original_title, T.vote_count, T.gender, T.max_amount_vote

FROM(SELECT d2.name, m2.original_title, m2.vote_count, d2.gender,
MAX(m2.vote_count) OVER (PARTITION BY d2.gender) AS max_amount_vote

FROM directors d2
JOIN movies m2
ON d2.id = m2.director_id
WHERE d2.gender > 0) AS T

ORDER BY T.gender ASC ; 


--10/ Nous aimerions obtenir quelques informations supplémentaires. Nous souhaitons connaître le budget moyen pour chaque catégorie de "Bucket_Budget_$"

SELECT 
T.name, T.original_title, T.budget,T.Budget_Bucket_$,
AVG(T.budget) OVER (Partition BY T.Budget_Bucket_$) AS avg_budget_per_cat

FROM(
	SELECT d.name, m.original_title, m.budget,
	

CASE 
	
	
	WHEN m.budget >= 1 AND m.budget <= 100         THEN '1$ - 100$'
	WHEN m.budget > 100 AND m.budget <= 10000      THEN '100$ - 10K$'
	WHEN m.budget > 10000 AND m.budget <= 100000     THEN '10K$ - 100K$'
	WHEN m.budget > 100000 AND m.budget <= 1000000   THEN '100K$ - 1M$'
	WHEN m.budget > 1000000 AND m.budget <= 100000000 THEN '1M$ - 100M$'
	WHEN m.budget > 100000000 AND m.budget <= 250000000 THEN '100M$ - 250M$'
	WHEN m.budget > 250000000 THEN '>250M$'
	
	ELSE 'NULL'
	
END AS Budget_Bucket_$

FROM directors d 
JOIN movies m 
ON d.id = m.director_id ) AS T

ORDER BY T.budget DESC ;

--11/ PERCENT_RANK() Créer des intervalles est intéressant, mais créer des intervalles répartis de manière égale peut être encore mieux dans certains cas !
-- Si le résultat de la question précédente, Buckets + AVG() OVER(), vous a intrigué, vous avez probablement remarqué qu'un des intervalles contient 
-- beaucoup plus de films que les autres. Cela est dû au fait que nos conditions étaient purement arbitraires.

-- 🤔 Pour cette question, nous allons utiliser PERCENT_RANK pour créer des intervalles ayant presque le même nombre de films.
-- Pour chaque film, nous aimerions ajouter une information supplémentaire (donc une colonne en plus). Vous allez créer plusieurs intervalles :
-- [0 - 0.2e percentile, 0.2 - 0.4e percentile, 0.4 - 0.6e percentile, 0.6 - 0.8e percentile, 0.8 - 1er percentile]
-- En plus de cette information, vous afficherez pour chaque film : le nom du réalisateur, le titre du film et le budget.



SELECT 
T.name, T.original_title, T.budget,T.Percent_ranking,

CASE 
	WHEN Percent_ranking >= 0 AND Percent_ranking <= 0.2 THEN '0 - 0.2e percentile'
	WHEN Percent_ranking > 0.2 AND Percent_ranking <= 0.4 THEN '0.2 - 0.4e percentile'
	WHEN Percent_ranking > 0.4 AND Percent_ranking <= 0.6 THEN '0.4 - 0.6e percentile'
	WHEN Percent_ranking > 0.6 AND Percent_ranking <= 0.8 THEN '0.6 - 0.8e percentile'
	WHEN Percent_ranking > 0.8 AND Percent_ranking <= 1 THEN '0.8 - 1er percentile'
	ELSE 'NULL'
	
END AS Budget_Bucket_$

FROM(
	SELECT d.name, m.original_title, m.budget,
	PERCENT_RANK() OVER (ORDER BY m.budget) AS Percent_ranking
	
	
FROM directors d 
JOIN movies m 
ON d.id = m.director_id 
WHERE m.budget > 0) AS T

ORDER BY T.budget ASC ;

--12/ Juste pour le fun, nous aimerions savoir combien de films il y a par catégorie dans la colonne 'Budget_Bucket_$'.

SELECT Budget_Bucket_$, Count(*) AS Number_of_movies

FROM(

SELECT 
	CASE 
		WHEN Percent_ranking >= 0 AND Percent_ranking <= 0.2 THEN '0 - 0.2e percentile'
		WHEN Percent_ranking > 0.2 AND Percent_ranking <= 0.4 THEN '0.2 - 0.4e percentile'
		WHEN Percent_ranking > 0.4 AND Percent_ranking <= 0.6 THEN '0.4 - 0.6e percentile'
		WHEN Percent_ranking > 0.6 AND Percent_ranking <= 0.8 THEN '0.6 - 0.8e percentile'
		WHEN Percent_ranking > 0.8 AND Percent_ranking <= 1 THEN '0.8 - 1er percentile'
		ELSE 'NULL'
	
	END AS Budget_Bucket_$

FROM(
	SELECT m.budget,
	PERCENT_RANK() OVER (ORDER BY m.budget) AS Percent_ranking
	
	
FROM movies m
WHERE m.budget > 0) AS T )T2

GROUP BY Budget_Bucket_$
ORDER BY Number_of_movies DESC ;

-- Question : Avez-vous d'autres idées pour créer des intervalles de manière plus astucieuse ?

-- Réponse :Une autre approche consiste à analyser la distribution des données à l’aide de graphiques (histogrammes, boxplots) 
--afin d’identifier les zones de concentration ou de dispersion.

--Observer la distribution des données sur un graphique. Cela permet de repérer les intervalles où les données sont plus espacées.

-- Nous pourrons ensuite regrouper nos données en catégories par clusters.


--13/ Ici, nous aimerions créer 5 intervalles, où chaque intervalle contient respectivement [752, 752, 752, 752, 751] films.
--Pour chaque intervalle, nous souhaitons connaître le nombre de films, le budget minimum de chaque intervalle, 
-- le budget maximum de chaque intervalle, et enfin le budget moyen de chaque intervalle.

SELECT 
    budget_interval,
    COUNT(*) AS number_of_movies,
    MIN(budget) AS min_budget,
    MAX(budget) AS max_budget,
    AVG(budget) AS avg_budget
FROM (
    SELECT 
        m.budget,
        NTILE(5) OVER (ORDER BY m.budget) AS budget_interval
    FROM movies m
    WHERE m.budget > 0
) AS T
GROUP BY budget_interval
ORDER BY budget_interval;









select *
from directors;

select * 
from woman;

select *
from movies;


SELECT name 
FROM sqlite_master 
WHERE type='table';
