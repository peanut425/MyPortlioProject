select * 
from MyPortflioProject..CovidDeaths
where continent is not null
order by 3,4

--select *  
--from MyPortflioProject..CovidVaccinations
--order by 3,4

 --Select the data that we are going to be using


select location, date, total_cases, new_cases, total_deaths, population
from MyPortflioProject..CovidDeaths
where continent is not null
order by 1,2


-- Looking at total cases vs total deaths

select location, date, total_cases, total_deaths, (CAST(total_deaths as float)/total_cases)*100 as DeathPercentage
from MyPortflioProject..CovidDeaths
--where location like '%Botswana%'
where continent is not null
order by 1,2

-- Looking at total cases vs location
-- Shows what percentage of populaion got Covid

select location, date, population, total_cases, (CAST(total_cases as float)/population)*100 as PopulationPercentage
from MyPortflioProject..CovidDeaths
--where location like '%Botswana%'
where continent is not null
order by 1,2

-- what country had the highest infection rates vs population

select location, population, MAX(total_cases) as HighestInfectionCount, MAX((CAST(total_cases as float)/population))*100 as HighestInfectionCountPercentage
from MyPortflioProject..CovidDeaths
where continent is not null
group by location, population
--where location like '%Botswana%'
order by HighestInfectionCountPercentage desc


-- CONTINENT
select continent, MAX(CAST(total_deaths as int)) as TotalDeathCount
from MyPortflioProject..CovidDeaths
where continent is not null
group by continent
--where location like '%Botswana%'
order by TotalDeathCount desc

-- showing the highest deaths

select location, MAX(CAST(total_deaths as int)) as TotalDeathCount
from MyPortflioProject..CovidDeaths
where continent is null
group by location
--where location like '%Botswana%'
order by TotalDeathCount desc

-- Showing continents with highest death counts
select continent, MAX(CAST(total_deaths as int)) as TotalDeathCount
from MyPortflioProject..CovidDeaths
where continent is not null
group by continent
--where location like '%Botswana%'
order by TotalDeathCount desc




-- Global numbers

select SUM(CAST(new_cases AS float)) as total_cases, SUM(CAST(new_deaths AS float)) as total_deaths, SUM(CAST(new_deaths as float))/SUM(CAST(new_cases as float))*100 as DeathPercntage
from MyPortflioProject..CovidDeaths
where continent is not null
--group by date
order by 1,2

-- Looking at the Total Population vs Vaccinations

select dea.continent, dea.location, TRY_CONVERT(date, dea.date), dea.population, vac.new_vaccinations 
, SUM(TRY_CAST(vac.new_vaccinations as float)) OVER (Partition by dea.location order by dea.location, TRY_CONVERT(date, dea.date)) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from MyPortflioProject..CovidDeaths dea
left join MyPortflioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and TRY_CONVERT(date, dea.date) = TRY_CONVERT(date,vac.date)
where dea.continent is not null
order by 2,3



--USE CTE

With PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, TRY_CONVERT(date, dea.date), dea.population, vac.new_vaccinations 
, SUM(CAST(vac.new_vaccinations as float)) OVER (Partition by dea.location order by dea.location, TRY_CONVERT(date, dea.date)) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from MyPortflioProject..CovidDeaths dea
left join MyPortflioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and TRY_CONVERT(date, dea.date) = TRY_CONVERT(date,vac.date)
where dea.continent is not null
--order by 2,3
)
Select *, (RollingPeopleVaccinated/population)*100
From PopvsVac



-- TEMP TABLE 

Create Table #PercentPopulationVaccinated
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
RollingPeopleVaccinated numeric
) 

insert into #PercentPopulationVaccinated
select dea.continent, dea.location, TRY_CONVERT(date, dea.date), dea.population, vac.new_vaccinations 
, SUM(CAST(vac.new_vaccinations as float)) OVER (Partition by dea.location order by dea.location, TRY_CONVERT(date, dea.date)) as RollingPeopleVaccinated
--,(RollingPeopleVaccinated/population)*100
from MyPortflioProject..CovidDeaths dea
left join MyPortflioProject..CovidVaccinations vac
     on dea.location = vac.location
	 and TRY_CONVERT(date, dea.date) = TRY_CONVERT(date,vac.date)
where dea.continent is not null
--order by 2,3

Select *, (RollingPeopleVaccinated/population)*100
From #PercentPopulationVaccinated

--Creating view to store data for later visualizations

CREATE VIEW PercentPopulationVaccinated AS  
SELECT 
    dea.continent, 
    dea.location, 
    TRY_CONVERT(date, dea.date) AS date,   
    dea.population, 
    vac.new_vaccinations,
    SUM(CAST(vac.new_vaccinations AS float)) 
        OVER (
            PARTITION BY dea.location 
            ORDER BY dea.location, TRY_CONVERT(date, dea.date)
        ) AS RollingPeopleVaccinated
FROM MyPortflioProject..CovidDeaths dea
LEFT JOIN MyPortflioProject..CovidVaccinations vac
    ON dea.location = vac.location
    AND TRY_CONVERT(date, dea.date) = TRY_CONVERT(date, vac.date)
WHERE dea.continent IS NOT NULL;

select *
from PercentPopulationVaccinated