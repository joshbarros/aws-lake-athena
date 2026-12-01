-- Evidence queries (run after setup.sql + MSCK REPAIR)
SELECT count(*) AS total FROM portfolio.repos;

SELECT language, count(*) AS repos, sum(stars) AS stars
FROM portfolio.repos
GROUP BY language
ORDER BY repos DESC
LIMIT 6;

-- partition pruning (C# is stored under lang='C_')
SELECT count(*) AS csharp FROM portfolio.repos WHERE lang = 'C_';
