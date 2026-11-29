# Diabetes _Cohort_R

#C0 Importer et préparer les données 

#C0.1 importez les tables patients, hygiene_vie, Historique_glycemique et consultations
Patients <- read.csv("Patients.csv", check.names = FALSE)
Hygiene_vie <- read.csv("hygiene_vie.csv", check.names = FALSE)
Historique_glycemique <- read.csv("Historique_glycemique.csv", check.names = FALSE)
Consultations_2_ <- read.csv("Consultations (2).csv", check.names = FALSE)
Antecedents_familiaux <- read.csv("Antecedents_familiaux.csv", check.names = FALSE)
Traitements <- read.csv("Traitements.csv", check.names = FALSE)
Expression_genique <- read.csv("Expression_genique.csv", check.names = FALSE)
Patients_centres <- read.csv("Patients_centres.csv", check.names = FALSE)
Centres_soins <- read.csv("Centres_soins.csv", check.names = FALSE)

# C0.1 Importations des données

# Examiner les noms des colonnes 
names(Patients)
names(Hygiene_vie)
names(Historique_glycemique)
names(Consultations_2_)
names(Antecedents_familiaux)
names(Traitements)
names(Expression_genique)
names(Patients_centres)
names(Centres_soins)

# Examiner les types de variables

str(Patients)
str(Hygiene_vie)
str(Historique_glycemique)
str(Consultations_2_)
str(Antecedents_familiaux)

# Examinez les valeurs manquantes
colSums(is.na(Patients))
colSums(is.na(Hygiene_vie))
colSums(is.na(Historique_glycemique))
colSums(is.na(Consultations_2_))

#C02 Appliquez les regles de nettoyage R1 à R5 du capstone

#R1 nettoyage de la variable sexe ou la colonne Sexe

# identifier les differentes valeurs sex (R1)
unique(Patients$Sexe) # 11 modalités trouvées
unique(Patients$Corticoïdes) #5 modalités trouvées

#comptons maintenant les modalités

table(Patients$Sexe, useNA = "ifany")  #f:1, F:923, femme:3, Femme:2, h: 1, H:1, homme: 1, m;3, M:561, na: 1, <NA>:1 
table(Patients$Corticoïdes, useNA = "ifany") ##case vide: 2, na: 1, Na: 1, Non: 1364, Oui: 128, <NA>: 4

#Passons au nettoyage
Patients_clean <- Patients

#Nettoyez la colonne Sexe;  R1

Patients_clean$Sexe <- ifelse(
  tolower(trimws(Patients_clean$Sexe)) %in% c("f", "femme"), "F",
  ifelse(
    tolower(trimws(Patients_clean$Sexe)) %in% c("m", "h", "homme"), "M",
    "Unknown"
  )
)

table(Patients_clean$Sexe, useNA = "ifany")

#la variable Sexe a été bien nettoyée
#F:929, M: 566, Unknown: 5

#Nettoyage la colonne Corticoides, donc R2

Patients_clean$Corticoïdes <- ifelse(
  is.na(Patients_clean$Corticoïdes) |
  tolower(trimws(Patients_clean$Corticoïdes)) %in% c("na", ""), "Non",
  Patients_clean$Corticoïdes
  )
table(Patients_clean$Corticoïdes, useNA = "ifany")

#la table corticoide a été bien nettoyée
# Non: 1372, Oui: 128

#Nettoyage R3
#identifier les ages impossibles
summary(Patients$`Âge (ans)`)
#afficher les ages superieures à 110
Patients$`Âge (ans)`[Patients$`Âge (ans)` > 110 & !is.na(Patients$'Âge (ans)')]
#Compter les ages superieures à 110
sum(Patients$`Âge (ans)` > 110, na.rm =TRUE)

#remplacons la colonne "Âge (ans)" par "Age"
names(Patients_clean)[names(Patients_clean) == "Âge (ans)" ] <- "Age"
#verifions si le remplacement a été effectué
names(Patients_clean)

#passons au nettoyage de R3
Patients_clean$Age[Patients_clean$Age > 110] <- NA

#Verifions le nettoyage
summary(Patients_clean$Age)
#verifions si les ages impossibles y sont encore
sum(Patients_clean$Age > 110, na.rm = TRUE)
#comptons les valeurs manquantes
sum(is.na(Patients_clean$Age))

#Nettoyage R4
#identifier la colonne activity_level ou niveau d´activité
names(Hygiene_vie)
#examiner les modalités 
unique(Hygiene_vie[["Niveau d'activité"]])

#preparation au nettoyage 
Hygiene_vie_clean <- Hygiene_vie

#renommer la colonne niveau d´activité (les accents m´embrouillent)
names(Hygiene_vie_clean)[
  names(Hygiene_vie_clean) == "Niveau d'activité"
] <- "Niveau_activite"

names(Hygiene_vie_clean)

#examiner les modalités
unique(Hygiene_vie_clean$Niveau_activite)

# R4 - Nettoyage de Niveau_activite
Hygiene_vie_clean$Niveau_activite <- ifelse(
  Hygiene_vie_clean$Niveau_activite == "faible",
  "Faible",
  Hygiene_vie_clean$Niveau_activite
)

#verifier si le nettoyage a été
table(Hygiene_vie_clean$Niveau_activite, useNA = "ifany")

#R5 Nettoyage consultations et antecedents familiaux

#examiner les doublons dans consultations
nrow(Consultations_2_)
duplicated(Consultations_2_) # trop long, pas le temps de lire 3609 lignes
sum(duplicated(Consultations_2_)) # juste 1 ligne de doublon
Consultations_2_[duplicated(Consultations_2_), ]
 #maintenant nettoyons les 1 doublons 
Consultations_2_clean <- Consultations_2_
#supprimons les doublons
Consultations_2_clean <- unique(Consultations_2_clean) 
#verifions les nombres de lignes apres le nettoyage
nrow(Consultations_2_clean) # maintenant on a 3608 lignes

#Nettoyage table antécedents familiaux
nrow(Antecedents_familiaux)  # 1662 lignes
#comptons les doublons
sum(duplicated(Antecedents_familiaux)) # 10 lignes dupliquées

#creons une copie pour le nettoyage
Antecedents_familiaux_clean <- Antecedents_familiaux
#supprimer les doublons
Antecedents_familiaux_clean <- unique(Antecedents_familiaux_clean)
#verifions le nombre de lignes apres le nettoyage
nrow(Antecedents_familiaux_clean) # 1652 lignes (10 ont été retiré)

#Verifions les effectifs chez Patient avant et apres le nettoyage
nrow(Patients) # 1500 effectifs
nrow(Patients_clean) # 1500 effectifs

#C03 Fusionnez les tables Patients et Hygiene_vie
#verifions les noms des colonnes que les deux tables ont en commun 
names(Patients_clean)
names(Hygiene_vie_clean)
sum(duplicated(Patients_clean[["ID patient"]]))
sum(duplicated(Hygiene_vie_clean[["ID patient"]]))

#comment choisir la jointure 
#regardons les differences entre patients présents uniquement dans Patients_clean

setdiff(
  Patients_clean[["ID patient"]],
  Hygiene_vie_clean[["ID patient"]]  # character(0)
  )

setdiff(
  Hygiene_vie_clean[["ID patient"]],
  Patients_clean[["ID patient"]])

#character (0), les deux commandes setdiff() donnent character (0), donc les meme identifiants sont present dans les deux tables
# aucun identifiant patient dupliqué n´a été détecté
#creons la fusion (inner Join, tous les patients ont une correspondance, donc Inner join = left join = right join= full join)

cohort_clean <- merge(
  Patients_clean,
  Hygiene_vie_clean,
  by = "ID patient",
)

#verifions les dimensions du tableau fusionné
dim(cohort_clean)
sum(duplicated((cohort_clean[["ID patient"]])))

#Examiner les premieres lignes 
head(cohort_clean)
colSums(is.na(cohort_clean)) #verification des valeurs manquantes
#la cohorte fusionnée comprends 1500 patients et 21 variables. 
#Une valeur manquante a été identifiée dans la variable Age -R3 Nettoyage
#Elle correspond probablement au nettoyage R3
#Aucune observation supplementaire n´a été supprimée. 

#C04 calculez l´IMC pour chaque patient et examinez la distribution de cette nouvelle variable

#Examiner les variables nécessaires 
summary(cohort_clean[["Poids (kg)"]])
summary(cohort_clean[["Taille (cm)"]])

#Renommer les colonnes 
names(cohort_clean)[
  names(cohort_clean) == "Poids (kg)"
] <- "Poids"

names(cohort_clean)[
  names(cohort_clean) == "Taille (cm)"
] <- "Taille"

names(cohort_clean)

#Calculons l´IMC

cohort_clean$IMC <- ifelse(
  !is.na(cohort_clean$Poids) &
  !is.na(cohort_clean$Taille) &
  cohort_clean$Poids > 0 &
  cohort_clean$Taille > 0,
  cohort_clean$Poids / (cohort_clean$Taille / 100)^2,
  NA_real_
)

#Resumé statistique de l´IMC 
summary(cohort_clean$IMC)
sum(is.na(cohort_clean$IMC))
dim(cohort_clean)
names(cohort_clean)

#Histogramme IMC 
hist(
  cohort_clean$IMC,
  main = "Distribution de l´IMC",
  xlab = "IMC (kg/m²)",
  ylab = "Nombre de patients"
)

#C1 Decrire la cohorte 
#Indiquez le nombre de patients
nrow(cohort_clean)
#indiquez l´age moyen
mean(cohort_clean$Age, na.rm = TRUE) #50,75 ans
#indiquez la median 
median(cohort_clean$Age, na.rm = TRUE) #51 ans
#l´age moyen et la median sont tres proches, ce qui ne suggere pas d´asymétrie marquée dans la distribution des ages. Mediane > Moyenne, legere asymetrie vers la gauche. 
#indiquez la glycemie moyenne
mean(cohort_clean$`Glycémie (mg/dL)`, na.rm = TRUE)  #glycemie moyenne est de 93,41 mg/dL. 
#cette valeur de la glycemie moyenne ne permet pas à elle seule d´identifier la proportions de patients presentant une glycemie élevée. 

#C1.2 Representez la distribution de la glycemie et classez la en trois categories: 
#normale (<100), altérée (100-125) ou plage diabétique (>= 126 mg/dL)

summary(cohort_clean$`Glycémie (mg/dL)`)

cohort_clean$Categorie_glycemie <- ifelse(
  cohort_clean$`Glycémie (mg/dL)` < 100, 
  "Normale",
  ifelse(
    cohort_clean$`Glycémie (mg/dL)`< 126, 
    "Altérée",
    "Plage diabétique"
  )
)

#sortir les categories en ordre avec factor()
cohort_clean$Categorie_glycemie_f <- factor(
  cohort_clean$Categorie_glycemie,
  levels = c("Normale", "Altérée", "Plage diabétique")
)

#Afficher les differentes categories 
unique(cohort_clean$Categorie_glycemie_f)
#compter les patients par catégorie
table(cohort_clean$Categorie_glycemie_f, 
      useNA = "ifany")

#calculer les pourcentages
prop.table(table(cohort_clean$Categorie_glycemie_f))*100

#representer la distribution de la glycemie
pourcentages <- prop.table(
  table(cohort_clean$Categorie_glycemie_f))*100

barplot(
  pourcentages,
  main = "Répartition des catégories de glycémie",
  xlab = "Catégorie de glycémie",
  ylab = "Pourcentage de patients (%)",
  ylim = c(0, 100)
)

#identifier les differentes modalités du tabagisme
unique(cohort_clean$Tabagisme)  #deux categories (Oui et Non)
#comptons les patients dans chaque groupe
table(cohort_clean$Tabagisme, useNA = "ifany")  # Non(1211), Oui (289)

#C1.3 Glycemie moyenne selon le tabagisme
moyenne_tabagisme <- aggregate(
  cohort_clean[["Glycémie (mg/dL)"]],
  by = list(Tabagisme = cohort_clean$Tabagisme),
  FUN = mean,
  na.rm = TRUE
)
#Affichez les resultats
moyenne_tabagisme # Oui (glycemie moyenne: 93,91903 mg/dL) et Non (glycemie moyenne: 93,29273)
#les fumeurs presentent une glycemie moyenne legerement superieure à cette des non-fumeurs.
#mais nous ne pouvons pas affirmer que le tabagisme provoque cette différence ou qu´elle est statistiquement significative

#renommer x dans les resultats de moyenne_tabagisme
names(moyenne_tabagisme)[2] <- "Glycemie_moyenne"
moyenne_tabagisme

# Representer graphiquement
barplot(
  moyenne_tabagisme$Glycemie_moyenne,
  names.arg = moyenne_tabagisme$Tabagisme,
  main = "Glycemie moyenne selon le tabagisme",
  xlab = "Statut tabagisme",
  ylab = "Glycémie moyenne (mg/dL)"
)

#identifiez les modalités de qualité de l´alimentation 
names(cohort_clean)

unique(cohort_clean$`Qualité de l'alimentation`) #3 qualité d´alimentations
#Moyennement équilibrée, peu équilibrée, et Équilibrée 
#classer ces modalités avec factor 
cohort_clean$qualite_alimentation_f <- factor(
  cohort_clean[["Qualité de l'alimentation"]],
  levels = c("Peu équilibrée", 
             "Moyennement équilibrée", 
             "Équilibrée")
)
unique(cohort_clean$qualite_alimentation_f)
#comptons les patients dans chaque groupe
table(cohort_clean$qualite_alimentation_f, useNA = "ifany")
#peu équilibrée (755), Moyennement équilibrée (665), Équilibrée (80)

#C1.3 Glycemie moyenne selon la qualité de l´alimentation
moyenne_qualite_alimentation <- aggregate(
  cohort_clean[["Glycémie (mg/dL)"]],
  by = list(Qualite_Alimentation= cohort_clean$qualite_alimentation_f),
  FUN = mean,
  na.rm = TRUE
)

#Affichez les resultats

moyenne_qualite_alimentation 

# la glycemie moyenne diminue en fonctionnement de la qualité de l´alimentation
# on observe une glycemie est élevée pour une alimentation peu équilibrée (95,18212 mg/dL) et basse pour une alimentation équilibrée (88,60250)
#peu equilibrée glycemie (95,18212 mg/dL > 91,98406 mg/dL (moyennement équilibrée) > 88,60250 mg/dL Équilibrée)
#mais nous ne pouvons pas affirmer que la qualité de l´alimentation provoque cette différence ou qu´elle est statistiquement significative

#renommer la colonne x de moyenne_qualite_alimentation
names(moyenne_qualite_alimentation)[2] <- "Glycemie_moyenne"
moyenne_qualite_alimentation

# Representer graphiquement

barplot(
  moyenne_qualite_alimentation$Glycemie_moyenne,
  names.arg = moyenne_qualite_alimentation$Qualite_Alimentation,
  main = "Glycemie moyenne selon la qualité de l´alimentation",
  xlab = "Qualité de l´alimentation",
  ylab = "Glycémie moyenne (mg/dL)"
)

#C2

#C2.1 Tabagisme et glycémie
#la glycemie moyenne differe-t-elle entre les fumeurs et les non-fumeurs? 

#C1 : identifiez la variable reponse et la variable de regroupement
#la variable reponse: la variable qu´on souhaite étudier: la glycémie
#la variable de regroupement: celle qui permet de separer les variables en groupe: le status tabagisme
#la methode appropriée pour repondre à cette question: 
# test t de student pour échantillons independant, quels sont ces conditions?
#test t de welch passent aussi pour 2 échantillons independants
#Contrairement au test t de student qui necessite l´egalité des variances, le test t de welsch n´exige pas que les deux groupes aient la meme variance. 

#C2.2 verifier les conditions d´application de la methode d´analyse choisie et commentez les resultats
# Condition: 
##  1. variable quantitative: ici la glycemie est mesurée numériquement en mg/dL 
##  2. Groupes indépendants: chaque patient appartient à un seul groupe; fumeur (289 patients) ou non-fumeurs (1211 patients)
##  3. Distribution des données: examiner la forme des distributions, examiner aussi les valeurs extremes dans chaque groupe
##  4. Taille des échantillons(n> 30): suffisament grand pour rendre le test raisonnablement robuste

#Comparer la distribution de la glycemie selon le statut tabagisme

boxplot(
  cohort_clean[["Glycémie (mg/dL)"]] ~ cohort_clean$Tabagisme,
  main = "Distribution de la glycémie selon le tabagisme",
  xlab = "Statut tabagique",
  ylab = "Glycémie (mg/dL)",
  varwidth = TRUE
)

# le boxplot: 
#les deux groupes comportent des effectifs importants
#distributions centrales relativement proches 
#valeurs élevées potentiellement atypiques sont presentes dans les deux groupes, en grande partie chez les non fumeurs. 
#difference entre les moyenne est 0,63 mg/dl; moyenne chez les non-fumeurs: 93,29 mg/dL, chez les fumeurs: 93,92 mg/dL 

#calculer l´ecart type (SD)
aggregate(
  cohort_clean[["Glycémie (mg/dL)"]],
  by = list(Tabagisme = cohort_clean$Tabagisme),
  FUN = sd, 
  na.rm = TRUE
)     
#écart type chez les non-fumeurs (17,97 mg/dL) > chez les fumeurs 14,93 mg/dL; dispersion globale legerement plus important chez les non-fumeurs. 
#le test de welch est retenu;ne tient pas compte de l´egalité des variances. 
#interpretation des resultats en tenant compte des valeurs extremes et de l´hypothese d´indépendance des observations.

#C2.3 realisons le test t de welch avec t.test()
#question: la glycemie moyenne differe-t-elle entre les fumeurs et les non-fumeurs? 
#la difference observée des moyennes est d´environ 0,63 mg/dL
#est ce que ces données sont suffissant pour conclure à une difference de moyenne entre les deux groupes? 
# H0 : µ fumeurs = µ non-fumeurs
# H1: µ fumeurs # µ non-fumeurs
# test bilateral(two-sided test): on ne connait pas le sens de la difference des moyennes 

test_welsch <- t.test(
  cohort_clean[["Glycémie (mg/dL)"]] ~ cohort_clean$Tabagisme,
  var.equal = FALSE,
  alternative = "two.sided",
  conf.level = 0.95
)

#Afficher les resultats
test_welsch  
#p-value > 0,05; intervalle de confiance contient 0 (zero), nous ne rejettons pas H0: égalité des moyennes

#Interpretation du test t de welch
#Glycemie moyenne Non = 93.29 mg/dL
#Glycemie moyenne Oui = 93.92 mg/dL
#difference (Non-oui) = -0.63 mg/dL 
#t = -0.65 ; df = 507.18 ; p = 0.5389
#IC 95% = [-2.63; 1.37] mg/dL
#p > 0.05 : abscence de difference statistiquement significative entre les deux groupes
#nous ne rejettons pas H0.
#difference observée est faible, ne permet pas de conclure à une association entre le statut tabagique et la glycémie moyenne


#C3 Qualité de l´alimentation et glycémie
#Question: la glycémie differe-t-elle entre les trois catégories de qualité alimentaire?

#C3.1 identifions la variable reponse et la variable de regroupement 
#variable reponse : glycémie
#variable de regroupement: les trois categories de qualité alimentaire

#presentez une representation graphiques explorant la distribution de la glycemie en fonction de la qualité de l´alimentation

boxplot(
  cohort_clean[["Glycémie (mg/dL)"]] ~ cohort_clean$qualite_alimentation_f,
  main = "Distribution de la glycémie selon la qualité alimentaire",
  xlab = "qualité d´alimentation",
  ylab = "Glycémie (mg/dL)",
  varwidth = TRUE
)

#presentez des statistiques descriptives par groupe

aggregate(
  cohort_clean[["Glycémie (mg/dL)"]],
  by = list(Alimentation = cohort_clean$qualite_alimentation_f),
  FUN = function(x) c(
    n= sum(!is.na(x)),
    moyenne = mean(x, na.rm = TRUE),
    mediane = median(x, na.rm = TRUE),
    ecart_type = sd(x, na.rm = TRUE)
  )
)

#interpretation: 
# Moyenne par groupes: Peu equilibrée 95.18 > moyennement équilibrée 91.98 > équilibrée 88.60
# la glycemie diminue progressivement avec la qualité alimentaire
#Mediane par groupes: peu équilibrée 92.10 > moyennement équilibrée 91.30 > équilibrée 87.40
# les medianes suivent une tendance décroissante presque similaire
#Ecart type par groupes: peu équilibrée 19.91 > moyenne équilibrée 14.27 > équilibrée 1.71
#le groupe "peu equilibrée" presente la plus forte dispersion des glycémies, et aussi plusieurs valeurs élevées atypiques sur le boxplot.

#une analyse statistique inférentielle est nécessaire pour déterminer si les differences observées sont statistiquement significatives. 


#C3.2 choisir et justifiez une methode statistique qui repond à la question de recherche

#ici nous voulions comparer trois moyennes et la methode appropriée
#Anova à un facteur (One-Way Anova) est adéquate
#Deux variantes pour comparer les moyennes de plusieurs groupes, mais quel choisir? 
#Anova classique: égalité des variances, adaptées lorsque les conditions sont respectées
#Anova de welch: pas d´égalité des variances; utile lorsque les variances ou effectifs diffèrent

#Regardons maintenant mes resultats en C3.1: 
#les effectifs sont très differents: 80 patients chez équilibrée contre 665 (M. équilibrée) et 755 dans peu équilibrée
#écart types ne sont pas identique, celui du groupe "peu équilibrée" est plus élevée

#ces observations renden ANOVA de welsch plus preferable à Anova classique, car elle ne necessite pas l´égalité des variables. 

#verifier l´homogenité des variances avec le test de levene
#H0 : var1 = var2 = var3
#H1: au moins une variance diffère

#installons le package car, parce qu´on a besoin de ce package pour le test de levene
install.packages("car")

#changer le package
library(car)

#Test de levene
leveneTest(
  cohort_clean[["Glycémie (mg/dL)"]] ~
    cohort_clean$qualite_alimentation_f,
  center = median
)

#p < 0.05 on rejete Ho (Hypothese d´égalité des variances)
# les variances different, donc Anova de welch est plus adapté 
#effectifs sont déséquilibrés; donc carer trois moyennes indépendants
#cela renforce le choix de l´Anova de Welch

#C3.3  Anova welch test 

anova_welch <- oneway.test(
  cohort_clean[["Glycémie (mg/dL)"]] ~
    cohort_clean$qualite_alimentation_f,
  var.equal = FALSE
)

#Afficher les résultats
anova_welch

#Interpretation: 
#p < 0.05 nous rejettons H0; donc les trois moyenne ne sont pas toute égales au sens du test statistique
#mais les resultats ne precisent pas quelles paires de groupes presentent des differences significatives

#C3.4 precisez si et quels groupes different et discutez la pertinence clinique des differences obserbées

#comparaisons post-hoc de Games-Howell

#Installer rstatix
install.packages("rstatix")
#charger le package
library(rstatix)

#Effectuer les comparaisons
#Afficher les p-valeurs adjustées

resultats_GH <- games_howell_test(
  data = cohort_clean,
  formula = `Glycémie (mg/dL)` ~ qualite_alimentation_f
)

print(resultats_GH, width = Inf)
View(resultats_GH)

#Interpretation:

#1er comparaison: p.adj = 0.00136 < 0.05, les patients ayant une alimentation moyennement équilibrée presente une glycemie moyenne significativement inferieure de 3.20 mg/dL à celle des patients ayant une alimentation peu équilibrée
#2ieme comparaison: p.adj = 0.000504 < 0.05, les patients avec une alimentation équilibrée ont une moyenne significativement inferieure de 6.58 mg/dL à celle du groupe "peu équilibrée
#3ieme comparaison: p.adj = 0.100 > 0.05, la difference de 3.38 mg/dL entre les groupes "moyennement équilibrée" et "équilibrée" n´est pas statistiquement significative.
#cette analyse observationelle ne permet pas de conclure que la qualité alimentaire est la cause des differences de glycémie.
#leur pertinence clinique ne peut pas etre établie sur la seule base de leur significativité statistique. De plus, aucune relation causale ne peut etre déduite de cette analyse. 

#C4: Evolution de la glycémie chez un meme patient 

# C4.1 conserver le spatients ayant des mesures à au moins deux dates distinctes; selectionnez leurs premieres et dernieres observations datées
#Examiner l´historique glycémique
names(Historique_glycemique)
str(Historique_glycemique)
head(Historique_glycemique, 10)

# identifier les patients ayant au moins deux dates differentes
#charger la librarie dplyr
library(dplyr)

#selectionner le spatients ayant des mesures à au moins deux dates distinctes
historique_eligible <- Historique_glycemique %>%
  filter(
    !is.na("ID patient"),
    !is.na(`Date de mesure`),
    !is.na("Glycémie (mg/dL)")
  ) %>%
  group_by(`ID patient`) %>%
  filter(n_distinct(`Date de mesure`) >= 2) %>%
  ungroup()

#verifier 
#Nombre de patients éligibles 
n_distinct(historique_eligible[["ID patient"]])
#Nombre total de mesures conservées 
nrow(historique_eligible)

#selectionnez la premiere date de mesure des patients 
#Premiere mesure de glycémie par patient 
premiere_mesure <- historique_eligible %>%
  arrange(`ID patient`, `Date de mesure`) %>%
  group_by(`ID patient`) %>%
  slice(1) %>%
  ungroup()
#verifier le nombre de patients
nrow(premiere_mesure)

#selectionnez la derniere date de mesure des patients
derniere_mesure <- historique_eligible %>%
  arrange(`ID patient`, `Date de mesure`) %>%
  group_by(`ID patient`) %>%
  slice(n()) %>%
  ungroup()

#verifier le nombre de patients
nrow(derniere_mesure)  # ici nous avons toujours 1500
#verifions si certains patients ont plusieurs observations à la meme date 
doublons_date <- historique_eligible %>%
  count(`ID patient`, `Date de mesure`) %>%
  filter(n > 1)

nrow(doublons_date) # ici nous avons 2 doublons

#C4.1 Examiner les dates répétées 
doublons_date
#Affichiez les mesures concernées
mesures_doublons <- historique_eligible %>%
  inner_join(
    doublons_date,
    by = c("ID patient", "Date de mesure")
  ) %>%
  select(
    `ID patient`,
    `Date de mesure`,
    `Glycémie (mg/dL)`
  )

mesures_doublons

#afficher toutes les colonnes dans ma console 
print(mesures_doublons, width = Inf)

#verifions si les dates repetées sont les premieres ou derniere date 
historique_eligible %>%
  filter(`ID patient` %in% c("P712", "P799")) %>%
  group_by(`ID patient`) %>%
  summarise(
    premiere_date = min(`Date de mesure`),
    derniere_date = max(`Date de mesure`),
    .groups = "drop"
  )
#ici on voit que les doublons concernent les dernieres dates de mesure des patients P712 et P799
#en plus nous avons pas l´heure pour determiner quelle mesure a été fais en premier
#utiliser la moyenne de ces deux glycemies fait ces deux derniers jours pour ces deux patients devient plus raisonnable

derniere_mesure <- historique_eligible %>%
  group_by(`ID patient`) %>%
  filter(`Date de mesure` == max(`Date de mesure`)) %>%
  summarise(
    date_finale = first(`Date de mesure`), 
    glycemie_finale = mean(`Glycémie (mg/dL)`),
    .groups = "drop"
  )

#verification 
nrow(derniere_mesure)

#premiere glycémie de chaque patient
premiere_mesure <- historique_eligible %>%
  group_by(`ID patient`) %>%
  filter(`Date de mesure` == min(`Date de mesure`)) %>%
  summarise(
    date_initiale = first(`Date de mesure`),
    glycemie_initiale = mean(`Glycémie (mg/dL)`),
    .groups = "drop"
  )

#reunir les premiere et dernieres glycémies

glycemie_suivi <- premiere_mesure %>%
  inner_join(
    derniere_mesure,
    by = "ID patient"
  )
#verifier 
nrow(glycemie_suivi)

head(glycemie_suivi, 10)
#ma console étant petite je ne vois pas tout le resultat de head() ci dessus
View(glycemie_suivi)

glycemie_suivi%>%
  filter(`ID patient` %in% c("P712", "P799")) %>%
  print(width = Inf)

#C4.2 calculer le delta glycémique (glycémie finale -glycémie initiale)
glycemie_suivi <- glycemie_suivi %>%
  mutate(
    delta_glycemie = glycemie_finale - glycemie_initiale
  )

#Examiner les résultats
View(glycemie_suivi)
#Delta negatif: la glycémie a diminué
#Delta positif: la glycémie a augmenté 
#Delta Zéro: La glycémie est restée identique

#Statistiques descriptives du delta 
summary(glycemie_suivi$delta_glycemie)

#moyenne = -0,5266 mg/dL; la glycemie a legerement diminué entre la premiere et la derniere mesure. 
#mediane = 0,45 mg/dL; la moitié des patients présente un delta inférieur ou égal à -0,45 mg/dL et l´autre moitié un delta supérieur ou égal à cette valeur 
#Q1 et Q3: les 50% centraux des patients presentent des variations comprises entre -8,80 et +7,425 mg/dL; kes évolutions individuelles sont assez dispersées, meme si la moyenne est proche de zéro
#valeurs extremes: 
#Delta minimum: -37,20 mg/dL: une importante diminution 
#Delta maximum: +39,90 mg/dL: une augmentation importante
#En conclusion: certains ont vu leur glycémie diminuer tandis que d´autres l´ont vue augmenter. 

#Distribution des variations de glycémie
hist(
  glycemie_suivi$delta_glycemie,
  main = "Distribution des variations de glycémie",
  xlab = "Delta glycémique (mg/dL)",
  ylab = "Nombre de patients",
  col = "lightblue",
  border = "white"
)

# Ligne verticale indiquant l´abscence de variation
abline(v = 0, col = "red", lwd = 2)

#Ajouter une explication sous le graphique 
mtext(
  "Neg: diminution | Pos: augmentation",
  side = 1,
  line = 4,
  cex = 0.8
)

#C4.3 determiner su la glycémie moyenne a significativement cahngé entre les deux mesures 

#test t apparié pour verifier si la variation moyenne entre la premiere et la derniere mesure est differente de zéro
test_apparie <- t.test(
  glycemie_suivi$glycemie_finale,
  glycemie_suivi$glycemie_initiale,
  paired = TRUE,
  conf.level = 0.95
)
test_apparie

#Interpretation: 
#H0: la variation moyenne de glycémie est égale à zéro
#H1: la variation moyenne de glycémie est differente de zéro
#p-value = 0.07794 > 0.05 nous ne rejettons pas H0 au seuil de 5%
#la glycémie a diminué en moyenne de 0,53 mg/dL, mais cette diminution n´est pas statistiquement significative. 
#l´intervalle de confiance contient également zéro, ce qui est cohérent avec notre conclusion.

#C5 modelisation de la glycémie 

#C5.1 quelle methode choisir? 
#determiner si la glycémie peut etre modélisée en fonction de cinq variable (age, IMC, le tabagisme, l´activité physique hebdomadaire, la qualité de l´alimentation)
#nous utiliserons une régression linéaire multiple: 
#variable réponse: glycémie est quantitative 
#étudier plusieurs variables explicatives
#estimer l´association de chaque facteur avec la glycémi, tenir compter des facteurs inclus dans le modèle 

#C5.2 verifier les variables du modele
names(cohort_clean)
#variable reponse (Y): Glycémie (mg/dL)
#variable explicative (X1): Age
#variable explicative (X2): IMC
#variable explicative (X3): Tabagisme
#variable explicative (X4): Activité physique (min/sem)
#variable explicative (X5): qualite_alimentation_f

#nous allons utiliser une regression linéaire multiple avec lm()
#preparation des données ppur la modélisation
donnees_modele <- cohort_clean %>%
  select(
    `Glycémie (mg/dL)`,
    Age,
    IMC,
    Tabagisme,
    `Activité physique (min/sem)`,
    qualite_alimentation_f
  ) %>%
  filter(complete.cases(.))

#nombre de patients inclus dans le modele
nrow(donnees_modele)
str(donnees_modele)

#C5.3 Regression lineaire multiple
modele_lineaire <- lm(
  `Glycémie (mg/dL)` ~
    Age +
    IMC +
    Tabagisme +
    `Activité physique (min/sem)` +
    qualite_alimentation_f,
  data = donnees_modele
)

#resultats du modele 
summary(modele_lineaire)

# Interpretation des coefficients: 
# Age: coef.= +0,3306 mg/dL; P-valeur= 0,001 < 0,05. Association statistiquement significative. Une année supplementaire est associée à une augmentation moyenne estimée de 0,33mg/dL.
# IMC coef. = +0,62 mg/dL; p-valeur= 0,001 < 0,05. Association significative.Une augmentation d´une unité d´IMC ~ une augmentation moyenne estimée de 0,62 mg/dL.
# Tabagisme coef. = +0,8783; p-valeur = 0,4 > 0,05. Association pas statistiquement significative.
# Activité physique coef. = -0,0098, p-valeur = 0,038 < 0,05. une legere diminution moyenne de la glycemie (0,98 mg/dL pour 100 min) est observée.Association est statistiquement significative, mais faible. 
# Qualité alimentaire: Par rapport au groupe "peu equilibrée", la glycémie moyenne est inferieur de 1,82 pour le groupe "normalement équilibrée" et 6,33 pour le groupe "Equilibrée. 
# les deux coef de qualité alimentaire 1,82 mg/dL et 6,33 mg/dL sont significatifs 
# on ne peut pas concluire une causalité entre les variables explicatives et toutes ces associations statistiques.

#R² = 0,1566; variabilité expliquée : 15,66 %; donc les variables incluses dans le modele expliquent environ 15,66% de la variabilité observée de la glycémie. 
#modele significatif; F-statistic : 46,17, p-valeur inferieure à 0,001.
# est ce qu´on peut predire certaines valeurs de glycemie avec ce modele? 
#explication limitée

#C5.4 verifier les conditions d´application de la regression lineaire multiple

par(mfrow = c(2, 2))
plot(modele_lineaire)
par(mfrow = c(1, 1))

#Interpretations: 
#Residual vs Fitted: linearité imparfaite possible et hetéroscédasticité suspectée. Residus dispersés autour de 0, augmentation de leur dispersion vers la droite. 
#Normal Q-Q: normalité des residus pas satisfaisante; le spoints s´´ecartent nettement vers la droite et surtout à droite. 
#scale-location: variance des residus pas constante; la courbe rouge augmente avec les valeurs predites
#Residual vs Leverage: Quelques observations ont des residus importants ou un leverage élevé

#verifier l´hétéroscédasticité avec le test de Breusch-Pagan

library(lmtest)

bptest(modele_lineaire)

#indicateur BP: 119,99
#Degrés de liberté: 6
#p-valeur: 2,2 * 10^-16
#H0 : la variance des erreurs est constante (homoscédasticité)
#H1: la variance des erreurs n´est pas constante (hétéroscédasticité)
#p < 0,05 nous rejettons H0
#modele presente une hétéroscédasticité statistiquement significative
#le graph Scale-Location le prouve

cook <- cooks.distance(modele_lineaire)

sum(cook > 4 / nobs(modele_lineaire))  #71
#71 observations sur 1499 dépassent le seuil indicatif de cook 4/n, soit environ 4,7% des observations

#C5.5 Évaluer la qualité globale du modele.

summary(modele_lineaire)

# R²: 0,1566: le modele explique 15,66% de la variabilité de la glycémie
# R² adjusté: 0,1532: pouvoir explicatif limité apres adjustement
# Erreur standard résiduelle: 16,04 mg/dL: Dispersion résiduelle autour des prédictions
# F(6, 1492): 46,17 Test global du modèle
# p-valeur globale: 0,001: Modele globalement significatif selon le test classique.

#C5.6 comparer deux modeles 
#comparrer le modele complat avec un modele sans qualité alimentaire 

modele_restreint <- lm(
  `Glycémie (mg/dL)` ~
    Age +
    IMC +
    Tabagisme +
    `Activité physique (min/sem)`,
  data = donnees_modele
)

#comparer les indicateurs des deux modèles 
summary(modele_restreint)

AIC(modele_lineaire, modele_restreint)

#Interpretation: 
#Modele complet (Mc), Modele restreint (Mr; sans qualite alimentaire)
#Indicateur; Modèle complet (Mc); Modèle restreint (Mr) 
# Variables explicatives; Mc 5 ; Mr 4
#R² ; Mc 0,1566 ; Mr 0,1491: élevé pour Mc, donc la qualité alimentaire ameliore legerement la proportion de variabilité expliquée
#R² adjsuté ; Mc 0,1532 ; Mr 0,1468
#Erreur standard residuelle; Mc 16,04 ; Mr 16,10
# AIC ; Mc 12 581,9 ; Mr 12 591,2; la difference d` AIC = Mc AIC - Mr AIC = 9,3. AIC du modele complet est inferieur de 9,3 points du modele restreint.
#nousconservons le modele complet, car l´ajout de la qualite alimentaire ameliore son adjustement. 

#C5.6 Modelisation des anomalies glycemiques

cohort_clean <- cohort_clean %>%
  mutate(
    glycemie_elevee = ifelse(
      `Glycémie (mg/dL)` >= 126,
      1,
      0
    )
  )

#verifier les effectifs
table(cohort_clean$glycemie_elevee) #0: 1450; 1: 50 

#preparer les données
donnees_logistique <- cohort_clean %>%
  select(glycemie_elevee, Age, IMC, Tabagisme) %>%
  filter(complete.cases(.))
#verifier les effectifs
nrow(donnees_logistique)
table(donnees_logistique$glycemie_elevee) # 0: 1449, 1:50

#adjustons le modle
modele_logistique <- glm(
  glycemie_elevee ~ Age + IMC + Tabagisme,
  data = donnees_logistique,
  family = binomial(link = "logit")
)

summary(modele_logistique)

#transformer les coefficients logistique en Odds ratios (variables explicatives) 
exp(coef(modele_logistique))
# regression logistique binaire est adjustée sur 1499 patients
#apres adjustement, l´age est significativement associé aux odds de glycemie élevée
#(OR = 1,104, p <0,001); IMC (OR = 1,090; p = 0,0123)
#pas d´association statistiquement significative pour le tabagisme (OR = 0,548; p = 0,2232)
#Age et IMC sont positivement associés à la presence d´une glycémie élevée dans cette cohorte, mais on ne peut pas établir une causalité

#obtenir les intervalles de confiance des odds ratios
# IC à 95 % des odds ratios
exp(confint(modele_logistique))
#Age: intervalle [1,077; 1,134] ne contient pas 1; Association statistiquement significative
#IMC [1,020; 1,168] ne contient pas 1; Association également significative
#Tabagisme [0,184; 1,323] contient 1. on ne peut donc pas conclure à une association statistiquement significative avec glycémie élevée. 

#C6.4 Évaluer la discrimination du modele
#evaluer la capacité du modele à distinguer les patients ayant une glycémie élevée des autres
#courbe ROC et AUC (Area Under the Curve)

#Intaller pROC
install.packages("pROC")
library(pROC)
# C6.4 Probabilités prédites 
probabilites <- predict(
  modele_logistique,
  type = "response"
)

# calcul de la courbe ROC 
roc_modele <- roc(
  donnees_logistique$glycemie_elevee,
  probabilites
)

#Afficher l´AUC
auc(roc_modele)   #AUC: 0,8501; bonne capacité de discrimination 

#AUC de 0,8501 signifie que lorsqu´on choisit au hasard un patient avec glycémie élevée et l´autre sans glycémie élevée, le modele attribue une probabilité prédite plus élevée au premier. 
#capacité de classement 85% en tenant compte des éventuelles égalités de scores. 
#ne pas confondre AUC avec accuracy, AUC 85% ne signifie pas predire à 85% si les patients ont une glycemie élevées ou pas. 
#Tracer la courbe ROC 
plot(
  roc_modele,
  main = "Courbe ROC du modèle logistique"
)

#C7 Exploration multivariée des données

#C7.1 examiner sept variables quantitatives 
#ACP (principal component Analysis, PCA en anglais) 
#resumer plusieurs variables quantitatives en un nombre reduit de dimensions. 

#selectionner les sept variables et verifier les valeurs manquantes

donnees_ACP <- cohort_clean %>%
  select(
    Age,
    IMC,
    `Glycémie (mg/dL)`,
    `Insuline (µUI/mL)`,
    `Activité physique (min/sem)`,
    `Sommeil (h/nuit)`,
    `Score alimentation (0-10)`
  )

#verifier les valeurs manquantes 
colSums(is.na(donnees_ACP))
#Age: 1 valeur manquante
#les six autres variable; de IMC à Score alimentation; n´ont pas de (0) valeur manquante
#on travaille avec 1499 patients 

#verification des valeurs et des échelles: variables quantitatives mais leurs échelles sont differentes 
#Anomalie à examiner 64 h de sommeil(h/nuit) par nuit, surement due à une erreur de saisie.

#ACP est sensible aux valeurs extremes, cette donnée (anomalie) doit etre traitée comme une valeur manquante.
summary(donnees_ACP)

#C7.1 prétraitement des données pour l´ACP 
donnees_ACP_clean <- donnees_ACP %>%
  mutate(
    `Sommeil (h/nuit)` = ifelse(
      `Sommeil (h/nuit)` > 24,
      NA,
      `Sommeil (h/nuit)`
    )
  )%>%
  filter(complete.cases(.))  #supprime les lignes avec valeurs manquantes (une ligne a été supprimé dan sla colonne Age et l´autre dans la colonne Sommeil)

#verifier le nombre de patients conservés 
nrow(donnees_ACP_clean) #1498 patients 

#verifier les valeurs manquantes
colSums(is.na(donnees_ACP_clean)) 

#C7.2 Realiser une ACP centrée-reduite
#centrer: soustraire la moyenne de chaque variable
#reduire; diviser chaque variable par son écart type

modele_ACP <- prcomp(
  donnees_ACP_clean,
  center = TRUE,
  scale. = TRUE
)
#Résumé de l´ACP 
nrow(donnees_ACP_clean)
summary(modele_ACP)

#Interpretation: 
#ACP transforme nos 7 variables initiales en 7 nouvelles dimensions, appelées composantes principales (PC1, PC2, etc)
#PC1 explique 27,30 % de la variabilité totale des sept variables
#PC2 17,24% de variabilité supplémentaire 
#PC1 + PC2 = 44,54%, donc les deux composantes resument 44,54% de l´information statistique, mesurée ici par la variance totale des variables standarisées. 
#si on conserve 3 composntes, on obtient 59,09 %
#une representation des patients sur PC1 et PC2 sera donc utile pour explorer les tendances, mais ne resumera pas toute la diversité des données. 

#C7.3 Representer graphiquement l´importance des composantes et d´identifier les variables qui contribuent le plus à chacune

#visualiser la variance associée aux differentes composantes
plot(
  modele_ACP,
  type = "b",
  main = "Importance des composantes principales"
)

#identifier les variables qui contribuent aux composantes
#coefficients des variables sur les composantes

round(modele_ACP$rotation[, 1:3], 3)
#modele_ACP$rotation contient les coefficients (loadings) qui indiquent comment chaque composante est construite à partir des variables initiales standardisées

#la valeur absolue d´un coefficient joue un role important
#plus la valeur absolue d´un coefficient est grande, plus la variable contribue à la composante concernée
#PC1: Insuline: +0,540, IMC: +0,521, Glycémie: +0,490
#un coefficient negatif ne signifie pas que la variable est moins importante; il indique simplement une direction opposée sur l´axe

#Quelles varaiables dominent chaque composante?
#PC1 - 27,30 (Insuline (+0,540), IMC(+0,521), glycémie(+0,490); composante dominée par l´insuline, l´IMC et la glycémie
#PC2 - 17,24 (Score alimentaire (+0,437), IMC (+0,427), age(-0,427), Insuline (+0,411), Sommeil (-0,404)); Dimensions opposant plusieurs caracteristiques métaboliques et comportementales
#PC3 - 14,54 (Activité physique (+0,759), score alimentaire(+0,438), age(+0,391)); Dimension principalement liée à l´activité physique. 

# Variance expliquée en pourcentage

variance_pct <- 100 * modele_ACP$sdev^2 /
  sum(modele_ACP$sdev^2)

barplot(
  variance_pct,
  names.arg = paste0("PC", 1:7),
  main = "Variance expliquée par les composantes",
  xlab = "Composantes principales",
  ylab = "Variance expliquée (%)"
)

#C7.4 Projection des patients sur PC1 et PC2

plot(
  modele_ACP$x[, 1],
  modele_ACP$x[, 2],
  main = "Projection des patients sur PC1 et PC2",
  xlab = "PC1 (27,30%)",
  ylab = "PC2 (17,24%)",
  pch = 16,
  cex = 0.5,
  col = "steelblue"
)

#Ajouter les axes de reference
abline(h = 0, v = 0, col = "red", lty =2)

#Que represente les points et les axes?
#Axe horizontal PC1 (27,30%): represente principalement les variations liées à l´insuline, à L´IMC et à la glycemie
#Axe verticale PC2 (17,24%): oppose notament le score alimentaire, l´IMC et l´insuline à l´age et au sommeil. 
#les lignes rouges: represente la valeur zero sur les deux composantes.ce sont des repères, pas des seuils médicaux. 
#nous savons deja que ces deux axes expliquent ensemble 44,54 % de la variance totale. 

#Observation: 
#un nuage principal autour du centre: concentration de la majorité des patients autour de l´origine (0,0); ceci montre que beaucoup de patients presentent des profils relativement proches sur ces deux dimensions. 
#pas de groupement nettement sépares: nous ne voyons pas de nuages distincts avec des espaces vides entre eux.
#pas facile d´identifier des sous-groupes clairement séparés sur PC1 et PC2.
#à droite du graphique, quelques patients ont des valeurs PC! élevées, notament entre 3 et 6.
#presence des profils plus atypiques sur les variables caracterisant PC1
#plusieurs points situés tres à droite présentent également des valeurs négatives sur PC2. cela forme une légère extension du nuage vers le bas à droite, sans constituer un groupe clairement isolé. 

#Interpretation: 
#nous avions vu à 7.3 que  l´insuline, IMC et la Glycémie avec des coefficients PC1 positifs et relativement élevés.
#par conséquent, les patients situés à droite (PC1 élevé) tendent à présenter des valeurs plus élevées d´insuline, d´IMC et de glycémie, relativement aux autres patients
#À gauche, c´est également l´inverse.
# il s´agit d´une tendance statistique, et non d´une regle valable pour chaque patient.