--Q1.1 show the first 10 rows of patients
select * from patients
limit 10;

--Q1.2 list the patients older than 80
select patient_id, age, sex, glucose_mg_dl
from patients
where age > 80
order by age desc;
-- there is a woman with 278 years old and that is very surprising.

--Q1.3 list the care centres located in Wallomia, sorted by name
select *
from care_centres
where region like 'Wallonie%'
order by centre_name ASC;

--Q1.4 list the different blood groups, without repeating them
select distinct blood_group
from patients;

--Q1.5 list the patients whose glucose is 126 mg/dL or more
select patient_id, age, glucose_mg_dl
from patients
where glucose_mg_dl >= 126
order by glucose_mg_dl DESC;

--Q1.6 show all treatments of patient P335, sorted by start date
select *
from treatments
where patient_id = 'P335'
order by start_date ASC, end_date ASC;

--Q1.7 show all measurements of patient P365 sorted by date
select measure_date, glucose_mg_dl, weight_kg, HbA1c_pct
from glucose_history
where patient_id = 'P365'
order by measure_date ASC;
-- when does this patient`s history start?
-- the patient´s measurement history starts on April 5, 2020.

--Q1.8 list the patients whose sex is not recorder at all.
select patient_id, sex
from patients
where sex is null;
--just for test 
select patient_id, sex
from patients
where sex = NULL;
--avec ce code tu ne recois rien comme resultat(there is nothing like a result)

--Part A2 -Counting and grouping

--Q2.1 How many rows are there in patients, in glucose_history and in consultations?
select count(*) as n_rows 
from patients;  -- n_rows = 1500

select count(*) as n_rows 
from glucose_history gh;  --n_rows = 11565

select count(*) as n_rows 
from consultations c ;   -- n_rows = 3609

--Q2.2 return the minimum, maximum and average age (2 decimals), and average glucose (1 decimal)
select round(AVG(age), 2) as mean, --Mean = 50.9
		MIN(age) as min,  -- MIN = 18
		MAX(age) as max   -- MAX = 278
from patients p 

select round(AVG(glucose_mg_dl)::numeric, 1) as mean,  --Mean = 93,4
		MIN(glucose_mg_dl) as min,          -- MIN = 62
		MAX(glucose_mg_dl) as max           -- MAX = 200.9
from patients p 
-- The raw average age is unreliable because an impossible age (278) is present.

--Q2.3 count the patients for each value of sex. 
select sex, 
count(*)from patients p 
group by sex
order by sex;
--How many different values do you see? 12 differents values (femme, H, M, na, F, f, [NULL], h, NA, homme, Femme, m)
--How many patients are really women? 4 valeurs (femme, F, f, Femme)
--How many patients are really men? 5 Valeurs (H, M, h, homme, m)
--How many patients are unknown? 3 valeurs (NA, [NULL], na)
--comment regrouper les femmes et les hommes sur SQL et compter le nombre des hommes et femmes de maniere groupé

select 
sex,
case
	when sex in ('F', 'f','femme', 'Femme') then 'Femme'
	when sex in ('H','M', 'h', 'homme', 'm') then 'Homme'
	else 'Inconnu'
end as sex_clean
from Patients;

with patients_clean as (
	select
		sex,
		case
			when sex in ('F', 'f','femme', 'Femme') then 'Femme'
	when sex in ('H','M', 'h', 'homme', 'm') then 'Homme'
	else 'Inconnu'
		end as sex_clean
		from patients p 
		)
select sex_clean, count(*) as n_patients
from patients_clean group by sex_clean;

--Q2.4 Same question for corticosteroids
select corticosteroids, 
count(*)from patients p 
group by corticosteroids;
-- How many values of corticosteroids: 6 valeurs (Non, [NULL], Oui, NA, Na, na)
--which values should not be there? 4 valeurs ([NULL], NA, Na, na)

--Q2.5 Same question for activity_level in lifestyle?
select activity_level, 
count(*)from lifestyle l  
group by activity_level;

--How many values? 4 valeurs (Faible, faible, Modérée, Élevée)
--what is wrong? deux valeurs de Faible (312) et faible (1)

--Q2.6 count the measurements per year with the number of different patients each year

select
	substr(measure_date::text, 1, 4) as year,
	count(*) as n_measurements,
	count(distinct patient_id) as n_patients
from glucose_history gh
group by SUBSTR(measure_date::text, 1,4)
order by year;
-- from 2020 to 2023, the number of measurements and distict patients remains exactly the same every year (92 measurements and 46 patients) from 2024 onwards (à partir), these numbers increase significantly and vary from year to year.
--92/46 = 2 signifie que chaque patient a effectué en moyenne 2 mesures par an entre 2020-2023
--une autre methode 
SELECT
    EXTRACT(YEAR FROM measure_date) AS year,
    COUNT(*) AS n_measurements,
    COUNT(DISTINCT patient_id) AS n_patients
FROM glucose_history
group by extract(year from measure_date)
order by year;
-- SUBSTR() travaille sur du texte et EXTRACT() sur les dates. Group by regroupe les lignes par année pour pouvoir les compter.

--Q2.7 count the rows and the different patients from each drug_class in treatments, most frequent first
select drug_class,
	count(*) as n_drug,
	count(distinct patient_id) as n_patients
from treatments t
group by drug_class 
order by n_drug desc; 

-- deux manieres differentes et meme resultats
select drug_class,
	count(drug_class) as n_drug,
	count(distinct patient_id) as n_patients
from treatments t
group by drug_class 
order by n_drug desc; 

--Q2.8 Duplicates. Find the rows that appear twice in consultation, then in family_history 
select count(*) as n_rows
from consultations c 
group by patient_id, consult_date, consult_type, provider, reason
having count(*) > 1; --ce code affiche uniquement le nimbre de repetitions (n_rows)

select
	patient_id,
	consult_date,
	consult_type,
	provider,
	reason,
count(*) as n_rows
from consultations c 
group by patient_id, consult_date, consult_type, provider, reason
having count(*) > 1; --celui ci montre plus de details (les colonnes qui se repetent)

--family_history
select
	patient_id,
	relative,
	condition,
count(*) as n_rows
from family_history fh 
group by patient_id,relative, condition
having count(*) > 1; 

--Q2.9 find the patients who have two measurments on the same date in glucose_history 
select patient_id, measure_date,
 count(*) AS n_measurements
from glucose_history gh 
group by patient_id, measure_date
having count(*) > 1;

--Q2.10 which glucose values appear most often in glucose_history? 

select glucose_mg_dl,
  COUNT(*) AS n_frequency
FROM glucose_history
GROUP BY glucose_mg_dl
ORDER BY n_frequency DESC
LIMIT 5; -- la valeur la plus frequente est 58 mg_dl avec 114 occurences
-- is the first realistic? cette valeur est tres faible. une glycemie inferieure à 70 mg_dl correspond à une hypoglycémie. 

-- Part A3 - Cleaning the data

--Q3.1 Apply R1 (modifie f, femmme, Femme, F to F) and also m, h, homme to M)

select patient_id, sex
from patients
where lower(sex) in ('f', 'femme');

Update patients p
set sex = 'F'
where lower(sex) in ('f', 'femme');
--observons si les anciennes valeurs de f, femme, Femme ont disparu et sont desormais regroupées sous F
SELECT sex, COUNT(*) AS n_patients
FROM patients
GROUP BY sex;

--pour les hommes maintenant ('h', 'H', 'h', 'homme`, 'm')
select patient_id, sex
from patients
where lower(sex) in ('h', 'm', 'homme');

Update patients p
set sex = 'M'
where lower(sex) in ('h', 'm', 'homme');

SELECT sex, COUNT(*) AS n_patients
FROM patients
GROUP BY sex;

-- pour les valeurs manquantes
select patient_id, sex
from patients
where sex is null or sex not in ('F', 'M');

Update patients p
set sex = 'Unknown'
where sex is null or sex not in ('F', 'M');

SELECT sex, COUNT(*) AS n_patients
FROM patients
GROUP BY sex;

-- Q3.2 check that none of these patients actually receives a corticosteroid
--regardons d´abord les differents tableaux
select drug_class, patient_id
from treatments t;

--regardons la colonne corticosteroids groupés afin de voir les valeurs qui seront changés plutard.
select corticosteroids, 
count(*)from patients p 
group by corticosteroids; -- nous avons les valeurs tel que Non (1364), Oui(128), Null (2), Na 1, NA 4, na 1.

--repondons maintenant à la question: check that none odf these patient actually receives a corticosteroid  and whose patient has a strange corticosteroids value
select *
from treatments t 
where drug_class = 'Corticoïdes'
	and t.patient_id IN(
		select p.patient_id
		from patients p 
		where corticosteroids is null
		or lower(corticosteroids) = 'na'
		or corticosteroids = ''
); -- les colonnes sont vides. cela veut dire que les colonnes sont vides

-- How many rows do you get? The query returned 0 rows. No corticosteroid tretments were found among patients with missing or unusual corticosteroids values. 

select count (*) as n_treatments
from treatments t
where drug_class = 'Corticoïdes'
	and t.patient_id IN(
		select p.patient_id
		from patients p 
		where corticosteroids is null
		or lower(corticosteroids) = 'na'
		or corticosteroids = ''
); -- ce resultat confirme qu´il ya 0 ligne

--Apply R2 (change Na, na, Na, and empty to Non by corticosteroid
SELECT patient_id, corticosteroids
FROM patients
WHERE corticosteroids IS NULL
   OR LOWER(corticosteroids) = 'na'
   OR corticosteroids = '';

--modifie les valeurs manquantes en NON
Update patients p 
set corticosteroids = 'Non'
where corticosteroids is null
	OR lower (corticosteroids) = 'na'
	or corticosteroids = '';
--on verifie
select corticosteroids, 
count(*)from patients p 
group by corticosteroids; -- c´est bon ca a donné: Oui (128), Non (1372)

--Q3.3 Apply R3, then compute the minimum, maximum and average age again
--verifieons les patients concernés
SELECT patient_id, age, sex
FROM patients
WHERE age > 110

update patients p 
set age = NULL
where age > 110;

-- how much did the average, maximum, minimum change?
select round(AVG(age), 2) as mean, --Mean = 50.9
		MIN(age) as min,  -- MIN = 18
		MAX(age) as max   -- MAX = 278
from patients p 
--ici le maximum a changé de 278 à 85, et aussi la moyenne de 50.9 à 50.75, donc une difference de 0.15
--After applying R3, the minimum age remained 18 years, while the maximum age decreased from 278 to 85 years. The average age decreased from 50.70 to 50.75 years, a difference of 0.15 years.

--Q3.4 Apply R4 (change faible to Faible) and check activity_level again.
select activity_level
from lifestyle l 
where lower(activity_level) = 'faible';

select activity_level
from lifestyle l 
where activity_level = 'faible';-- pour voir exactement les une valeur de faible 

--modifions la faible à Faible, donc R4
update lifestyle l 
set activity_level = 'Faible'
where activity_level = 'faible';
--verifions
select activity_level, 
count(*)from lifestyle l  
group by activity_level;

--Q3.5 Apply R5 by creating two clean copies, then count their rows: 
create table if not exists consultations_clean 
as select distinct * 
from consultations; 

select count(*) as n_consultations
from consultations_clean;
-- comparer le nombre de doublons supprimés 
select
	(select count(*) from consultations) as avant,
	(select count(*) from consultations_clean) as apres;
--avant 3609 et apres 3608

create table family_history_clean
as select distinct *
from family_history;

--comparons les valeurs avant et apres 
select
	(select count(*) from family_history) as avant,
	(select count(*) from family_history_clean) as apres;
-- avant on avait 1662 et apres 1652

--Part A4 - Analysis on clean data

--Q4.1 give the number of patients, their percentage (1 decimal) and their average for each sex

SELECT sex, 
	COUNT(*) AS n_patients,  --929 for 'F', 566 for 'M', 5 for 'Unknown'
	Round(100.0 * COUNT(*) / 1500, 1) as percentage,  --61.9% for 'F', 37.7% for 'M' and 0.3% for 'Unknown'
	Round (AVG (age), 2),  --50.44 for 'F', 51,27 for 'M' and 48.8 for 'UNknown'
	MIN(age) as Min,   --18 for 'F', 18 for 'M' and 19 for 'Unknown'
	Max(age) as Max    -- 85 for 'F', 85 for 'M', 71 for 'Unknown'
FROM patients
GROUP BY sex;

--voir les ages des patients 'Unknown', pas demandé dans l´exo.
select patient_id, sex, age
from patients
where sex = 'Unknown'; 

--Q4.2 count the patients in each glucose category , with their average age
select
	case 
		when glucose_mg_dl < 100 then 'Normal' --1104 n_patients
		when glucose_mg_dl < 126 then 'Impaired' --346 n_patients
		else 'Diabetes range'           -- 50
	end as glucose_category,
count(*) as n_patients,
round(AVG(age), 2) as mean      -- 55.83 for 'Impaired', 48.2 for 'Normal' and 71.78 for 'Diabetes range'
from patients p 
group by glucose_category; 
	
--Q4.3 count the consultations per year in consultations_clean		
select
	substr(consult_date::text, 1, 4) as year,
	count(*) as n_consultations
from consultations_clean
group by SUBSTR(consult_date::text, 1,4)
order by year;	

select
	extract(year from consult_date) as year,
	count(*) as n_consultations
	from consultations_clean
	group by extract(year from consult_date)
	order by year;
--augmentation de 2024 à 2025, Augmentation(%) = (N2025 -N2024)/N(2024)*100
--(1715 - 1471)/1471 * 100= 16.59%, on ne peut comparer 2023 et 2026 avec les autres années
--2023 (nombre 88)surement pas tous les 12 mois de l´année et l´année 2026 (334) n´est pas encore fini donc surement pour cela qu´on ne peut pas comparer ces années avec les autres années. 
-- voyons le premier jour de la consultation de 2023 et aussi la fin de la derniere date de la consultation 2026
SELECT
    EXTRACT(YEAR FROM consult_date) AS year,
    MIN(consult_date) AS first_date,
    MAX(consult_date) AS last_date
FROM consultations_clean
GROUP BY EXTRACT(YEAR FROM consult_date)
ORDER BY year;
--ici je vois que l´année 2026 commence en 03.01.2026 s´arrete en 22.06.2026 alors que celle de 2023 commence le 20.01.2023 et se termine le 30.12.2023, donc carement une année entiere en 2023, mais pourquoi juste 88 
SELECT
   EXTRACT(MONTH FROM consult_date) AS month,
   	COUNT(*) AS n_consultations
FROM consultations_clean
WHERE EXTRACT(YEAR FROM consult_date) = 2023
GROUP BY EXTRACT(MONTH FROM consult_date)
ORDER BY month;
-- avec ce code on voit peu de consultations en 2023 (Ja(2),Fe(),Ma(2)Av(2)Ma(1)Ju(6)Jl(3)Ao(7)Se(6)Oc(9)No(21)De(29) donc c´est justement pour ca qu´on ne peut pas comparer 2023 et 2026 avec les autres années. 
-- Q4.4  count the consultations per type, most frequent first.
select consult_type,
  COUNT(*) AS n_frequency
FROM consultations_clean
GROUP BY consult_type
ORDER BY n_frequency desc;
--Medecine generale(893), Suivi diabetologique (824), endocrinologie(801), Diététique(783), Prévention(161), Bilan(146)

--Q4.5 How many measurments show a glucose of 126 mg/dL or more and how many different patients do they concern? 

select
 count(*) AS n_measurements,
 count(distinct patient_id) as n_patients
from glucose_history gh 
where glucose_mg_dl >= 126 ; ---n_measurements: 450 et n_patients : 82

--Q4.6 Give the number of measurements and the average HbA1c (2 decimals) per year. 
select 
	EXTRACT(YEAR FROM measure_date) AS year,
	count(*) as n_measurements,
	round(AVG(Hba1c_pct)::numeric, 2) as mean_hba1c
from glucose_history
group by EXTRACT(YEAR FROM measure_date)
order by year;
--Does Hba1c change over time? le nombre de mesures change beaucoup: 92 en 2023, 3513 en 2024 et 5530 en 2025
--et la moyenne d´hba1c rester relativement stable entre 7.05 et 7.10 de 2020a 2026. the number of measurement changes considerably over time, especially from 2024 onwards. However, the average Hba1c remains relatively stable at around 7% with only small fluctuations between years. Therefore, no increasing or decreasing trend in average Hba1c is observed over time.

--Q4.7 How many treatments are still ongoing(no end date), not counting the rows aucun traitement? 
select
count(*) as n_treatments
from treatments t 
where end_date is null
and drug_class != 'Aucun traitement' --!= = <>
--le nombre de traitements = 1194

--PART A5 Combining tables 

-- Q5.1 join patients and lifestyle to give the number of patients and their average glucose for each stress level

--first have a look on patient table and lifestyle table 
select * from patients p  limit 5;
select * from lifestyle l  limit 5;
--now join (make the exercise)
select l.stress_level,
	count(*) as n_patients,
	round(AVG(glucose_mg_dl)::numeric, 1) as avg_glucose
	from patients p
	join lifestyle l on l.patient_id = p.patient_id 
	group by l.stress_level;
--resultat des differents niveaux de stress: Faible : 370 patients: 90.6 mg_dl; moderée : 730 patients :93 mg_dl, Élevé: 400 patients: 96.7 mg_dl

--Q5.2 same question for activity level, then for smoker. which factor seems linked to glucose, and which does not? 
select l.activity_level,
	count(*) as n_patients,
	round(AVG(p.glucose_mg_dl)::numeric, 1) as avg_glucose
from patients p
join lifestyle l on l.patient_id = p.patient_id 
group by l.activity_level ;
--resultat des differents niveaux de activity_level: Faible : 313 patients: 95.5 mg_dl; moderée : 456 patients :93.9 mg_dl, Élevée: 731 patients: 92.2 mg_dl

--for smoker
select l.smoker,
	count(*) as n_patients,
	round(AVG(p.glucose_mg_dl)::numeric, 1) as avg_glucose
from patients p
join lifestyle l on l.patient_id = p.patient_id 
group by l.smoker ;
-- pour les fumeurs nous avons 289 patients et 93.9 de moyenne de glucose et pour les non fumeurs 1211 patients et 93.3 mg_dl de glucose
--which factors seems linked to glucose, and which does not? 
--l´activité physique semble associée au glucose, car les moyennes varient nettement selon le niveau d´activité alors que le tabagisme ne montre pas d´association évidente, car les moyennes sont tres proches.

--Q5.3 count the patients per region. you need patient_centre and care_centres
--first have a look of colonne´s names
select * from patient_centre pc  limit 5;
select * from care_centres cc   limit 5;

-- now by the question 
select cc.region,
	count(*) as n_patients
from patient_centre pc 
join care_centres cc  on cc.centre_id = pc.centre_id
group by cc.region ;

--voyons quel region a le plus grand nombre de patient
select cc.region,
	count(*) as n_patients
from patient_centre pc 
join care_centres cc  on cc.centre_id = pc.centre_id
group by cc.region
order by n_patients desc; --Bruxelles _capitale 

--Q5.4 give the number of patients and the average glucose for each type of care centre. 
select * from patients p  limit 5;
select * from patient_centre pc  limit 5;
select * from care_centres cc   limit 5;

--make the exercice
select 
	cc.centre_type,
	count(*) as n_patients,
	round(AVG(p.glucose_mg_dl)::numeric, 1) as avg_glucose
from patients p 
join patient_centre pc on pc.patient_id = p.patient_id 
join care_centres cc on cc.centre_id = pc.centre_id
group by cc.centre_type;

--Q5.5 compare the patients who have at least one relative with type 2 diabetes with the others
--regardons les differentes tables
select * from family_history fh  limit 5;
select * from family_history_clean   limit 30;

select
	count(*) as n_patients,
	round(AVG(p.glucose_mg_dl)::numeric, 1) as avg_glucose
from patients p
where patient_id IN
	(select patient_id 
	from family_history_clean
	where condition = 'Diabète de type 2');
-- n_patients: 117, avg_glucose: 101

SELECT
    COUNT(*) AS n_patients,
    ROUND(AVG(p.glucose_mg_dl)::numeric, 1) AS avg_glucose
FROM patients p
WHERE p.patient_id NOT IN (
    SELECT patient_id
    FROM family_history_clean
    WHERE condition = 'Diabète de type 2'
);
-- n_patients: 1383, avg_glucose: 92.8

--Q5.6 
--look where I can find antidiabetic
select distinct drug_class 
from treatments
order by drug_class;

SELECT DISTINCT drug_class, drug_name
FROM treatments
ORDER BY drug_class, drug_name; -- I find anti diabetic hier by drug_class

--now do the Q5.6
select t.drug_class,
	count(*) as n_patients,
	round(AVG(p.glucose_mg_dl)::numeric, 1) as avg_glucose
from patients p 
join treatments t on t.patient_id = p.patient_id
where t.drug_class ='Antidiabétiques'
group by t.drug_class
order by n_patients DESC; --ce code resume tous les medicaments antidiabetique et ne reponds pas à la question pour chaque medicament antidiabetique.
-- essayons un peu avec Drug_name si on peut repondre à la question: pourquoi le glucose est élévé pour les trois medicaments rares.

select t.drug_name,
	count(distinct p.patient_id ) as n_patients,
	round(AVG(p.glucose_mg_dl)::numeric, 1) as avg_glucose
from patients p 
join treatments t on t.patient_id = p.patient_id
where t.drug_class ='Antidiabétiques'
group by t.drug_name 
order by avg_glucose DESC;
--on constate un taux élévé de glucose pour les medicaments tel que: Sémaglutide (glu: 157.8 mg/dl), Insuline glargine (157.1 mg/dl), Empaglifone (144 mg/dl), parallelement on observe un faible nombre de patients qui prennent ces médicaments comparé à la metformine qui est un médicament connu. ce faible taux pourrait souligner que ces medicaments rares sont utilisés chez les patients ayant un diabete plus difficile à controler ou ou un diabete necessitant un traitement différent.
-- De plus chaque groupe de medicmanet rare ne contient que 9 à 12 patients, donc quelques valeurs élevées peuvent donc influencer la moyenne du glucose, cela ne prouve pas que ces medicmanets augmentent la valeur du glucose chez ces patients.
-- les 1345 patients sous metformine ne sont pas differents des patients des trois groupes, vu qu´un patient peut recevoir plusieurs médicaments. 

--Q5.7 count th epatients per stress level among those who received an antidepressant, then among the others. 
-- regardons d´abors la table lifestyle 
select * from lifestyle l  limit 10;
select * from treatments t 
where t.drug_class = 'Antidépresseurs'
limit 10;

select l.stress_level,
	count(distinct l.patient_id) as n_patients
from lifestyle l 
join treatments t  on t.patient_id = l.patient_id
where t.drug_class = 'Antidépresseurs'
group by l.stress_level; --le stress_ level avec le nombre de patient: Élevé =28, faible = 34, Moderé= 58 Total = 120 

select l.stress_level,
	count(distinct l.patient_id) as n_patients
from lifestyle l 
where not exists (
	select t.patient_id
	from treatments t
	where t.patient_id = l.patient_id 
	and t.drug_class = 'Antidépresseurs')
group by l.stress_level; -- Élevé = 372, Faible = 336, Modéré = 672 patients, Total= 1380

--Yes, this result is reasonnable. Only 120 patients (8%) received antidepressants, compared with 1380 patients (92%) who did not. 
--Moderate stress is the most common stress level in both groups. This suggests that taking antidepressants is not necessarily associated with a high stress level. Patients may also take other medications. 
--These results show an association, but they do not allow us to conclude whether antidepressants are effective

-- Q5.8 find the last measurment date in glucode_history (MAX). Then list thhe treatments that start after that date. Is that possible? 
select MAX(measure_date) as last_measurement
from glucose_history gh ; --derniere date de mesure: 28 juin 2026
-- maintenant regardons s´il ya d´autres traitements apres le 28.juin 2026
select * 
from treatments t 
where t.start_date > (
select MAX(measure_date)
from glucose_history gh); -- bien evidement, il ya d´autres traitements qui commencent apres cette date
-- is that possible? yes some treatments in tretament table starts after the last recorded glucose measurement on 28 juin 2026. The subquery finds the last measurement date in glucose_history, and the main query selects treatments that started after that date.
--This is possible because patients can start new treatments without having a new glucose measurement. 

-- Bonus

--B1 compute the BMI 
select 
	patient_id, 
	weight_kg / ((height_cm / 100.0) * (height_cm / 100.0)) as bmi
from patients;


select 
	patient_id,
	bmi,
	case
		when bmi > 18.5 THEN 'Underweight'
		when bmi < 25 THEN 'normal'
		when bmi < 30 THEN 'overweight'
		else 'obese'
		end as bmi_category
from (
	select
		patient_id,
		weight_kg / ((height_cm / 100.0) * (height_cm / 100.0)) as bmi
from patients
) as bmi_data; 
		
-- une autre methode plus adapté s´il ya les valeurs manquantes
select 
	patient_id,
	bmi,
	case
		when bmi > 18.5 then 'Underweight'
		when bmi > 25 then 'normal'
		when bmi > 30 then 'overweight'
		else 'obese'
		end as bmi_category
from (
	select
		patient_id,
		weight_kg / ((height_cm / 100.0) * (height_cm / 100.0)) as bmi
from patients
where height_cm > 0
	and weight_kg is not null
) as bmi_data; 

-- B2 find each patient´s most recent measurement 
select 
	gh.patient_id, 
	MAX(measure_date) as last_measurement
from glucose_history gh
group by gh.patient_id ; 

-- joined back to glucose_history and list the 10 highest Hba1c
select 
	gh.patient_id,
	gh.measure_date,
	gh.hba1c_pct
from glucose_history gh
join(select 
	gh.patient_id, 
	MAX(measure_date) as last_measurement
from glucose_history gh
group by gh.patient_id
) as latest
on gh.patient_id = latest.patient_id 
and gh.measure_date = latest.last_measurement
order by gh.hba1c_pct desc 
limit 10; 

-- pour compter toutes le lignes du Join
select count(*) as total_rows
from glucose_history gh
join (
	select 
	gh.patient_id, 
	MAX(measure_date) as last_measurement
from glucose_history gh
group by gh.patient_id
) as latest
on gh.patient_id = latest.patient_id 
and gh.measure_date = latest.last_measurement;

-- Join retourne en tout 1502 lignes, alors que la base de données contient 1500 patients. parce que certains patients ont plusieurs mesures de glucose enregistrés à leur date de mesures la plus recente.
--The Join returns all matching measurements, which can produce more than one row per patient. 

-- verifier un peu avec select distinct pour le nombre de patients differents:
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT gh.patient_id) AS unique_patients
FROM glucose_history gh
JOIN (
    SELECT patient_id,
           MAX(measure_date) AS last_measurement
    FROM glucose_history
    GROUP BY patient_id
) AS latest
ON gh.patient_id = latest.patient_id
AND gh.measure_date = latest.last_measurement;
 --avec count(Distinct gh.patient_id) on a retiré les patients qui été compté 2 fois et on revoit exactement 1500 patients.

--B3 
	
SELECT
    patient_id,
    measure_date,
    weight_kg,
    LAG(weight_kg) OVER (
        PARTITION BY patient_id
        ORDER BY measure_date
    ) AS previous_weight
FROM glucose_history
WHERE patient_id = 'P004'
ORDER BY measure_date;
-- le poids du patient P004 a diminué entre le 17 aout 2024 : 73.9 Kg au 21.aout 2024 : 67.7 kg de 6.2 kg en 4 jours. le patient a perdu 6.2 kg en seulement 4 jours
--deuxieme variation: le 02 mai 2026, le patient a pris 6 kg de plus mais sur plusieurs mois. 
--donc la premiere variation est particulierement importante: seulement en 4 jours le patient a perdu 6.2 kg










	
	


