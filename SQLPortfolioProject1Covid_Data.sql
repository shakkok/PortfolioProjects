SELECT *
FROM PortfolioProject.dbo.[owid-covid-data (1)]
WHERE Continent IS NOT NULL
ORDER by 3, 4

--SELECT *
--FROM PortfolioProject.dbo.CovidDeaths
--ORDER by 3, 4


SELECT 
    Location, 
    date, 
    total_cases, 
    total_deaths,
    (CAST(total_deaths AS DECIMAL(18,2)) / NULLIF(CAST(total_cases AS DECIMAL(18,2)), 0)) * 100 AS DeathPercentage
FROM PortfolioProject.dbo.CovidDeaths
WHERE Location LIKE '%states%'
AND Continent IS NOT NULL
ORDER BY 1, 2



SELECT 
    Location, 
    date, 
    Population,
    total_cases, 
    
    (CAST(total_cases AS DECIMAL(18,2)) / NULLIF(CAST(Population AS DECIMAL(18,2)), 0)) * 100 AS PercentPopulationInfected
FROM PortfolioProject.dbo.CovidDeaths
WHERE Continent IS NOT NULL
ORDER BY 1, 2

-- By Location  

SELECT 
    Location,  
    MAX(total_deaths) AS TotalDeathCount
FROM PortfolioProject.dbo.CovidDeaths
WHERE Continent IS NOT NULL
GROUP BY Location
ORDER BY TotalDeathCount desc;


-- By Continent

SELECT 
    Continent,  
    MAX(total_deaths) AS TotalDeathCount
FROM PortfolioProject.dbo.CovidDeaths
WHERE Continent IS NOT  NULL
GROUP BY Continent
ORDER BY TotalDeathCount desc;

-- Showing Continets With The Highest Death Count Per Population

SELECT 
    Continent,  
    MAX(total_deaths) AS TotalDeathCount
FROM PortfolioProject.dbo.CovidDeaths
WHERE Continent IS NOT  NULL
GROUP BY Continent
ORDER BY TotalDeathCount desc;


-- Global Numbers 


--SELECT  
--    date, 
--    SUM(new_cases),
--    SUM(new_deaths),
--    SUM(CAST(new_deaths AS DECIMAL(18,2)) / SUM(CAST(new_cases AS DECIMAL(18,2)) * 100 AS DeatPercentage 
--   -- total_cases, total_deaths, (CAST(total_deaths AS DECIMAL(18,2)) / NULLIF(CAST(total_cases AS DECIMAL(18,2)), 0)) * 100 AS DeathPercentage
--FROM PortfolioProject.dbo.CovidDeaths
----WHERE Location LIKE '%states%'
--WHERE Continent IS NOT NULL
--GROUP BY date
--ORDER BY 1, 2

SELECT   
    SUM(new_cases) AS total_new_cases,
    SUM(new_deaths) AS total_new_deaths,
    (CAST(SUM(new_deaths) AS DECIMAL(18,2)) / NULLIF(CAST(SUM(new_cases) AS DECIMAL(18,2)), 0)) * 100 AS DeathPercentage
FROM PortfolioProject.dbo.CovidDeaths
WHERE Continent IS NOT NULL
--GROUP BY date
HAVING SUM(new_cases) > 0
ORDER BY 1, 2;



-- Looking At Total Population VS Vaccination
SELECT dea.continent, dea.location, dea.date, dea.population, dat.new_vaccinations,
SUM(CAST(dat.new_vaccinations AS bigint)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
--(RollingPeopleVaccinated/dea.population)*100
FROM PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.[owid-covid-data (1)] dat
ON dea.location = dat.location
AND dea.date = dat.date
WHERE dea.continent IS NOT NULL
ORDER BY 2 ,3 




-- Looking At Total Population VS Vaccination
SELECT dea.continent, dea.location, dea.date, dea.population, dat.new_vaccinations,
SUM(CAST(dat.new_vaccinations AS bigint)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
--(RollingPeopleVaccinated/dea.population)*100
FROM PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.[owid-covid-data (1)] dat
ON dea.location = dat.location
AND dea.date = dat.date
WHERE dea.continent IS NOT NULL
ORDER BY 2 ,3 

-- Use CTE
WITH PopVsVac (continent, location, date, population,new_vaccinations, RollingPeopleVaccinated)
as
(SELECT dea.continent, dea.location, dea.date, dea.population, dat.new_vaccinations,
SUM(CAST(dat.new_vaccinations AS bigint)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.[owid-covid-data (1)] dat
ON dea.location = dat.location
AND dea.date = dat.date
WHERE dea.continent IS NOT NULL)
--ORDER BY 2 ,3

SELECT *, CAST(RollingPeopleVaccinated AS DECIMAL(18,2))/population*100
FROM PopVsVac



-- Temp Table
DROP TABLE IF EXISTS #PercentPopulationVaccinated

CREATE TABLE #PercentPopulationVaccinated
(continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccimatioms numeric,
rollingpeoplevaccinated numeric)



INSERT INTO #PercentPopulationVaccinated
SELECT dea.continent, dea.location, dea.date, dea.population, dat.new_vaccinations,
SUM(CAST(dat.new_vaccinations AS bigint)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.[owid-covid-data (1)] dat
ON dea.location = dat.location
AND dea.date = dat.date
WHERE dea.continent IS NOT NULL
--ORDER BY 2 ,3


SELECT *, CAST(RollingPeopleVaccinated AS DECIMAL(18,2))/population*100
FROM #PercentPopulationVaccinated

--  Creating View To Store Data For Future Visualisations

CREATE VIEW PercentPopulationVaccinated AS
SELECT dea.continent, dea.location, dea.date, dea.population, dat.new_vaccinations,
SUM(CAST(dat.new_vaccinations AS bigint)) OVER (PARTITION BY dea.location ORDER BY dea.location, dea.date) AS RollingPeopleVaccinated
FROM PortfolioProject.dbo.CovidDeaths dea
JOIN PortfolioProject.dbo.[owid-covid-data (1)] dat
ON dea.location = dat.location
AND dea.date = dat.date
WHERE dea.continent IS NOT NULL;
--ORDER BY 2 ,3

SELECT *
FROM PercentPopulationVaccinated
