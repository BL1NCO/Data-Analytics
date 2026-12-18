-- selecting data needed

select location,continent, date, total_cases, new_cases, total_deaths, population
from PortfolioProject..CovidDeaths
where continent is not null
order by 1, 2

-- total cases vs total deaths

select location, date, total_cases, total_deaths, (total_deaths / total_cases) * 100 as death_percentage
from PortfolioProject..CovidDeaths
where location like '%Morocco%'
order by 1, 2

-- total cases vs population

select location, date, total_cases, population, (total_cases / population) * 100 as case_percentage
from PortfolioProject..CovidDeaths
where location like '%Morocco%'
order by 1, 2

-- Countries with highest infection rate compared to population

select location, population, max(total_cases) as max_cases, max((total_cases / population)) * 100 as case_percentage
from PortfolioProject..CovidDeaths
group by location, population
order by 4 desc

-- highest death count per continent

select location, max(CAST(total_deaths as int)) as max_deaths
from PortfolioProject..CovidDeaths
WHERE continent is null 
	and location in('Asia',
    'Africa',
    'North America',
    'South America',
    'Oceania',
    'Europe')
group by location
order by 2 desc

-- global numbers

select date, sum(new_cases) as total_cases_per_date, sum(cast(new_deaths as int)) as total_death_per_date, sum(cast(new_deaths as int))/sum(new_cases) * 100 as death_percentage_per_date
from PortfolioProject..CovidDeaths
where continent is not null
group by date
order by 1

-- Total population vs vaccination

select dea.continent, dea.location, dea.date, population, 
new_vaccinations, 
sum(convert(int, new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as total_vac_per_country
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.date = vac.date
	and dea.location = vac.location
where dea.continent is not null
order by 2, 3

-- using cte to calculate the percentage of people vaccinated per location

with popvsvac (continent, location, date, population, new_vaccinations, total_vac_per_country)
as
(
select dea.continent, dea.location, dea.date, population, 
new_vaccinations, 
sum(convert(int, new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as total_vac_per_country
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.date = vac.date
	and dea.location = vac.location
where dea.continent is not null
--order by 2, 3
)
select *, (total_vac_per_country/population)*100 as vac_percentage
from popvsvac

-- using temp table to calculate the percentage of people vaccinated per location

drop table if exists #popvsvac
create table #popvsvac
(continent nvarchar(255), 
location nvarchar(255), 
date datetime, 
population numeric, 
new_vaccinations numeric, 
total_vac_per_country numeric)

insert into #popvsvac

select dea.continent, dea.location, dea.date, population, 
new_vaccinations, 
sum(convert(int, new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as total_vac_per_country
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.date = vac.date
	and dea.location = vac.location
where dea.continent is not null

select *, (total_vac_per_country/population)*100 as vac_percentage
from #popvsvac

-- creating views for later visualisations

-- vaccination percentage per population view

create view vac_percentage as 
select dea.continent, dea.location, dea.date, population, 
new_vaccinations, 
sum(convert(int, new_vaccinations)) over (partition by dea.location order by dea.location, dea.date) as total_vac_per_country
from PortfolioProject..CovidDeaths dea
join PortfolioProject..CovidVaccination vac
	on dea.date = vac.date
	and dea.location = vac.location
where dea.continent is not null

-- death percentage per date view

create view death_percentage as 
select date, sum(new_cases) as total_cases_per_date, sum(cast(new_deaths as int)) as total_death_per_date, sum(cast(new_deaths as int))/sum(new_cases) * 100 as death_percentage_per_date
from PortfolioProject..CovidDeaths
where continent is not null
group by date

-- death per continent view

create view death_count_per_continent as
select location, max(CAST(total_deaths as int)) as max_deaths
from PortfolioProject..CovidDeaths
WHERE continent is null 
	and location in('Asia',
    'Africa',
    'North America',
    'South America',
    'Oceania',
    'Europe')
group by location

-- infection rate per country

create view infection_rate_per_country as
select location, population, max(total_cases) as max_cases, max((total_cases / population)) * 100 as case_percentage
from PortfolioProject..CovidDeaths
group by location, population
