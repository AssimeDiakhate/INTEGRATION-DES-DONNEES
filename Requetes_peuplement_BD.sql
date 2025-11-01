-- Utilisation de la base de données de l'entrepôt
USE data_warehouse_sakila;

-- =============================================
-- PEUPLEMENT DES DIMENSIONS
-- =============================================

-- 1. Peuplement de la dimension Acteur
INSERT INTO DIM_ACTEUR (ACTOR_ID, FIRST_NAME, LAST_NAME)
SELECT actor_id, first_name, last_name
FROM sakila.actor;

-- 2. Peuplement de la dimension Catégorie
INSERT INTO DIM_CATEGORIE (CATEGORY_ID, NAME)
SELECT category_id, name
FROM sakila.category;

-- 3. Peuplement de la dimension Géographie

INSERT INTO DIM_GEOGRAPHIE (VILLE_, DISTRICT_, PAYS_, REGION_, CONTINENT)
SELECT 
    ci.city,
    a.district,
    co.country,
    w.Region,
    w.Continent
FROM sakila.city ci
JOIN sakila.country co ON ci.country_id = co.country_id
JOIN sakila.address a ON ci.city_id = a.city_id
JOIN world.country w ON co.country = w.Name
GROUP BY ci.city, a.district, co.country, w.Region, w.Continent;

-- 4. Peuplement de la dimension Temps
-- Déterminer la plage de dates des locations
INSERT INTO DIM_TEMPS (DATE_ID, DATE, JOUR, MOIS, TRIMESTRE, ANNEE)
SELECT DISTINCT 
    DATE(rental_date) AS DATE_ID,
    DATE(rental_date) AS DATE,
    DAY(rental_date) AS JOUR,
    MONTH(rental_date) AS MOIS,
    QUARTER(rental_date) AS TRIMESTRE,
    YEAR(rental_date) AS ANNEE
FROM sakila.rental

-- =============================================
-- PEUPLEMENT DES TABLES DE FAITS
-- =============================================

-- 1. Peuplement de la table Faits_Casting
INSERT INTO FAITS_CASTING (ACTOR_ID, CATEGORY_ID, NB_FILMS)
SELECT 
    fa.actor_id,
    fc.category_id,
    COUNT(DISTINCT f.film_id) AS nb_films
FROM sakila.film_actor fa
JOIN sakila.film f ON fa.film_id = f.film_id
JOIN sakila.film_category fc ON f.film_id = fc.film_id
GROUP BY fa.actor_id, fc.category_id;

-- 2. Peuplement de la table Faits_Location
INSERT INTO FAITS_LOCATION (ACTOR_ID, CATEGORY_ID, GEOGRAPHY_ID, DATE_ID, NB_LOCATIONS, MONTANT_TOTAL)
SELECT 
    fc.category_id,
    fa.actor_id,
    geo.GEOGRAPHY_ID,
    DATE(r.rental_date) AS DATE_ID,
    COUNT(r.rental_id) AS NB_LOCATIONS,
    SUM(p.amount) AS MONTANT_TOTAL
FROM sakila.rental r
JOIN sakila.payment p ON r.rental_id = p.rental_id
JOIN sakila.inventory i ON r.inventory_id = i.inventory_id
JOIN sakila.film f ON i.film_id = f.film_id
JOIN sakila.film_actor fa ON f.film_id = fa.film_id
JOIN sakila.film_category fc ON f.film_id = fc.film_id
JOIN sakila.customer cu ON r.customer_id = cu.customer_id
JOIN sakila.address a ON cu.address_id = a.address_id
JOIN sakila.city ci ON a.city_id = ci.city_id
JOIN sDIM_GEOGRAPHIE geo ON ci.country_id = geo.GEOGRAPHY_ID
GROUP BY fc.category_id, fa.actor_id, geo.GEOGRAPHY_ID, DATE(r.rental_date);

-- =============================================
-- VÉRIFICATION DES DONNÉES
-- =============================================

-- Vérification du nombre d'enregistrements dans chaque table
SELECT 'DIM_ACTEUR' AS table_name, COUNT(*) AS record_count FROM DIM_ACTEUR
UNION ALL
SELECT 'DIM_CATEGORIE', COUNT(*) FROM DIM_CATEGORIE
UNION ALL
SELECT 'DIM_GEOGRAPHIE', COUNT(*) FROM DIM_GEOGRAPHIE
UNION ALL
SELECT 'DIM_TEMPS', COUNT(*) FROM DIM_TEMPS
UNION ALL
SELECT 'FAITS_CASTING', COUNT(*) FROM FAITS_CASTING
UNION ALL
SELECT 'FAITS_LOCATION', COUNT(*) FROM FAITS_LOCATION;

-- Vérification de quelques données factuelles
SELECT 
    (SELECT COUNT(*) FROM FAITS_CASTING WHERE NB_FILMS > 0) AS casting_records_with_films,
    (SELECT COUNT(*) FROM FAITS_LOCATION WHERE NB_LOCATIONS > 0) AS location_records_with_rentals,
    (SELECT SUM(MONTANT_TOTAL) FROM FAITS_LOCATION) AS total_revenue;

