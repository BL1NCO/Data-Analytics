-- Data cleaning

select *
from PortfolioProject..NashvilleHousing

-- standardize date format

select SaleDateConverted
from PortfolioProject..NashvilleHousing

alter table NashvilleHousing
add SaleDateConverted Date;

update NashvilleHousing
set SaleDateConverted = CONVERT(date, SaleDate)

-- populate property adress data

select *
from PortfolioProject..NashvilleHousing
--where PropertyAddress is null
order by ParcelID

select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress
from PortfolioProject..NashvilleHousing a
join PortfolioProject..NashvilleHousing b
	on a.ParcelID = b.ParcelID
	and a.[UniqueID ] <> b.[UniqueID ]
--where a.PropertyAddress is null

update a
set PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
from PortfolioProject..NashvilleHousing a
join PortfolioProject..NashvilleHousing b
	on a.ParcelID = b.ParcelID
	and a.[UniqueID ] <> b.[UniqueID ]

-- breaking out adress into individual columns (adress, city, state)

select PropertyAddress, substring(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1) as adress,
	substring(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1) as city
from PortfolioProject..NashvilleHousing


alter table NashvilleHousing
add	PropertySplitAdress nvarchar(255);

update NashvilleHousing
set PropertySplitAdress = substring(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) - 1)

alter table NashvilleHousing
add PropertySplitCity nvarchar(255);

update NashvilleHousing
set PropertySplitCity = substring(PropertyAddress, CHARINDEX(',', PropertyAddress) + 1)

-- owner adress spliting

select OwnerAddress, PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3) as ownersplitadress,
	PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2) as ownersplitcity,
	PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1) as ownersplitstate
from NashvilleHousing

alter table NashvilleHousing
add	OwnerSplitAdress nvarchar(255);

update NashvilleHousing
set OwnerSplitAdress = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 3)

alter table NashvilleHousing
add OwnerSplitCity nvarchar(255);

update NashvilleHousing
set OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 2)

alter table NashvilleHousing
add OwnerSplitState nvarchar(255);

update NashvilleHousing
set OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'), 1)

-- change Y and N to "Yes" and "No" in SoldAsVacant Column

update NashvilleHousing
set SoldAsVacant = 'No'
where SoldAsVacant like 'n'

update NashvilleHousing
set SoldAsVacant = 'Yes'
where SoldAsVacant like 'y'

--select distinct(SoldAsVacant), count(SoldAsVacant)
--from NashvilleHousing
--group by SoldAsVacant
--ORDER BY 2

-- Remove duplicates 

with RowNumCTE as (
select *,
	ROW_NUMBER() over (
	partition by ParcelID, 
				PropertyAddress, 
				SaleDate, 
				SalePrice, 
				LegalReference
				order by UniqueID) as row_num
from PortfolioProject..NashvilleHousing
)
delete
from RowNumCTE
where row_num > 1

-- Remove unused columns

alter table PortfolioProject..NashvilleHousing
drop column PropertyAddress, SaleDate, OwnerAddress, TaxDistrict

-- Udating LandUse from "vacant res land" to "vacant residential land"

update NashvilleHousing
set LandUse = 'VACANT RESIDENTIAL LAND'
from NashvilleHousing
where LandUse like '%res %'

-- deleteing repeated properties rows

select *
from PortfolioProject..NashvilleHousing
order by PropertySplitAdress

with UnusedpropertiesCTE as (
select *,
	ROW_NUMBER() over (
	partition by LandUse, 
				PropertySplitAdress,
				LegalReference,
				SaleDateConverted
				order by UniqueID) as row_num
from PortfolioProject..NashvilleHousing
)
delete
from UnusedpropertiesCTE
where row_num > 1

