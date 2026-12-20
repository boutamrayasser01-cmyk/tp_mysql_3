-- M203 - Procédures stockées - Gestion des stagiaires
-- Base de préparation : gestion des stagiaires


CREATE DATABASE m203_gestion_stagiaires;
USE m203_gestion_stagiaires;

CREATE TABLE Secteur (
    CodSecteur INT PRIMARY KEY,
    NomSecteur VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE Filiere (
    NumFiliere INT PRIMARY KEY,
    NomFiliere VARCHAR(120) NOT NULL UNIQUE,
    CodSecteur INT NOT NULL,
    CONSTRAINT fk_filiere_secteur FOREIGN KEY (CodSecteur)
        REFERENCES Secteur(CodSecteur)
);

CREATE TABLE Module (
    NumModule INT PRIMARY KEY,
    NomModule VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE Programme (
    NumFiliere INT NOT NULL,
    NumModule INT NOT NULL,
    Coefficient DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (NumFiliere, NumModule),
    CONSTRAINT fk_programme_filiere FOREIGN KEY (NumFiliere)
        REFERENCES Filiere(NumFiliere),
    CONSTRAINT fk_programme_module FOREIGN KEY (NumModule)
        REFERENCES Module(NumModule),
    CONSTRAINT ck_programme_coefficient CHECK (Coefficient > 0)
);

CREATE TABLE Stagiaire (
    NumStagiaire INT PRIMARY KEY,
    NomStagiaire VARCHAR(100) NOT NULL,
    SexeStagiaire CHAR(1) NOT NULL,
    DateNaissance DATE NOT NULL,
    NumFiliere INT NOT NULL,
    CONSTRAINT fk_stagiaire_filiere FOREIGN KEY (NumFiliere)
        REFERENCES Filiere(NumFiliere),
    CONSTRAINT ck_stagiaire_sexe CHECK (SexeStagiaire IN ('F','M'))
);

CREATE TABLE Notation (
    NumModule INT NOT NULL,
    NumStagiaire INT NOT NULL,
    Note DECIMAL(4,2) NOT NULL,
    PRIMARY KEY (NumModule, NumStagiaire),
    CONSTRAINT fk_notation_module FOREIGN KEY (NumModule)
        REFERENCES Module(NumModule),
    CONSTRAINT fk_notation_stagiaire FOREIGN KEY (NumStagiaire)
        REFERENCES Stagiaire(NumStagiaire),
    CONSTRAINT ck_notation_note CHECK (Note BETWEEN 0 AND 20)
);

INSERT INTO Secteur VALUES
(10, 'Digital et informatique'),
(20, 'Gestion et commerce');

INSERT INTO Filiere VALUES
(101, 'Développement digital', 10),
(102, 'Data et intelligence artificielle', 10),
(103, 'Infrastructure et cybersécurité', 10),
(201, 'Gestion des entreprises', 20),
(202, 'Comptabilité et finance', 20);

INSERT INTO Module VALUES
(1, 'Communication professionnelle'),
(2, 'Algorithmique'),
(3, 'Bases de données'),
(4, 'HTML et CSS'),
(5, 'JavaScript'),
(6, 'Python'),
(7, 'Réseaux informatiques'),
(8, 'Statistiques'),
(9, 'SQL avancé'),
(10, 'API REST'),
(11, 'Gestion de projet'),
(12, 'Anglais professionnel'),
(13, 'Analyse des données'),
(14, 'Cybersécurité'),
(15, 'Comptabilité générale');

INSERT INTO Programme (NumFiliere, NumModule, Coefficient) VALUES
(101,1,1),(101,2,3),(101,3,3),(101,4,3),(101,5,4),(101,6,3),
(101,7,2),(101,8,2),(101,9,4),(101,10,3),(101,11,2),(101,12,1),
(102,1,1),(102,2,3),(102,3,3),(102,6,4),(102,8,4),(102,9,3),
(102,10,2),(102,11,2),(102,12,1),(102,13,4),(102,14,2),
(103,1,1),(103,2,2),(103,3,3),(103,4,2),(103,6,3),
(103,7,4),(103,9,3),(103,11,2),(103,12,1),(103,14,4),
(201,1,2),(201,11,3),(201,12,1),(201,13,2),(201,15,3),
(202,1,2),(202,8,3),(202,11,2),(202,12,1),(202,13,3),(202,15,4);

INSERT INTO Stagiaire VALUES
(1001,'Salma','F','2005-05-12',101),
(1002,'Youssef','M','2004-01-23',101),
(1003,'Amine','M','2006-10-07',101),
(1004,'Nadia','F','2003-04-16',101),
(1005,'Ilyas','M','2004-07-11',101),
(1006,'Sara','F','2005-02-14',102),
(1007,'Adam','M','2006-08-22',102),
(1008,'Lina','F','2005-12-02',102),
(1009,'Mehdi','M','2004-03-30',103),
(1010,'Ines','F','2006-06-25',103),
(1011,'Ayoub','M','2003-09-17',103),
(1012,'Karim','M','2004-11-06',201),
(1013,'Hanane','F','2005-05-09',201),
(1014,'Fatima','F','2003-01-21',202),
(1015,'Anas','M','2006-02-19',202);

INSERT INTO Notation (NumModule, NumStagiaire, Note) VALUES
(2,1001,14),(3,1001,16),(5,1001,18),(9,1001,15),
(1,1002,17),(2,1002,12),(3,1002,13),
(3,1003,18),(4,1003,15),(10,1003,16),
(1,1005,12),
(8,1006,15),(13,1006,17),(3,1006,14),
(2,1007,11),(9,1007,13),
(7,1009,17),(14,1009,19),
(1,1010,14),(11,1010,16),
(6,1011,9),
(11,1012,17),
(15,1014,15),(13,1014,18);
USE m203_gestion_stagiaires;

DELIMITER $$

-- =========================================================
-- PARTIE A : PROCÉDURES SIMPLES
-- =========================================================

-- Q1 : lister les filières (numéro + nom) par ordre alphabétique
DROP PROCEDURE IF EXISTS ps_lister_filieres$$
CREATE PROCEDURE ps_lister_filieres()
BEGIN
    SELECT NumFiliere, NomFiliere
    FROM Filiere
    ORDER BY NomFiliere;
END$$

-- Q2 : nombre total de filières (paramètre OUT)
DROP PROCEDURE IF EXISTS ps_nombre_filieres$$
CREATE PROCEDURE ps_nombre_filieres(OUT p_nombre INT)
BEGIN
    SELECT COUNT(*) INTO p_nombre
    FROM Filiere;
END$$

-- Q3 : filières d'un secteur (paramètre IN = nom du secteur)
DROP PROCEDURE IF EXISTS ps_filieres_secteur$$
CREATE PROCEDURE ps_filieres_secteur(IN p_secteur VARCHAR(100))
BEGIN
    SELECT f.NumFiliere, f.NomFiliere
    FROM Filiere f
    JOIN Secteur s ON s.CodSecteur = f.CodSecteur
    WHERE s.NomSecteur = p_secteur;
END$$

-- Q4 : stagiaires nés avant une date
DROP PROCEDURE IF EXISTS ps_stagiaires_avant_date$$
CREATE PROCEDURE ps_stagiaires_avant_date(IN p_date DATE)
BEGIN
    SELECT NumStagiaire, NomStagiaire, DateNaissance
    FROM Stagiaire
    WHERE DateNaissance < p_date;
END$$

-- =========================================================
-- PARTIE B : JOINTURES ET AGRÉGATIONS
-- =========================================================

-- Q5 : modules + coefficients d'une filière
DROP PROCEDURE IF EXISTS ps_modules_filiere$$
CREATE PROCEDURE ps_modules_filiere(IN p_filiere VARCHAR(120))
BEGIN
    SELECT m.NumModule, m.NomModule, p.Coefficient
    FROM Filiere f
    JOIN Programme p ON p.NumFiliere = f.NumFiliere
    JOIN Module m ON m.NumModule = p.NumModule
    WHERE f.NomFiliere = p_filiere;
END$$

-- Q6 : stagiaires sans aucune note (LEFT JOIN + IS NULL)
DROP PROCEDURE IF EXISTS ps_stagiaires_sans_note$$
CREATE PROCEDURE ps_stagiaires_sans_note()
BEGIN
    SELECT s.NumStagiaire, s.NomStagiaire
    FROM Stagiaire s
    LEFT JOIN Notation n ON n.NumStagiaire = s.NumStagiaire
    WHERE n.NumStagiaire IS NULL;
END$$

-- Q7 : nombre de modules par filière (même les filières sans module)
DROP PROCEDURE IF EXISTS ps_nombre_modules_filiere$$
CREATE PROCEDURE ps_nombre_modules_filiere()
BEGIN
    SELECT f.NomFiliere, COUNT(p.NumModule) AS NombreModules
    FROM Filiere f
    LEFT JOIN Programme p ON p.NumFiliere = f.NumFiliere
    GROUP BY f.NumFiliere, f.NomFiliere;
END$$

-- Q8 : nombre de modules par filière pour un secteur donné
DROP PROCEDURE IF EXISTS ps_modules_par_secteur$$
CREATE PROCEDURE ps_modules_par_secteur(IN p_secteur VARCHAR(100))
BEGIN
    SELECT f.NomFiliere, COUNT(p.NumModule) AS NombreModules
    FROM Secteur s
    JOIN Filiere f ON f.CodSecteur = s.CodSecteur
    LEFT JOIN Programme p ON p.NumFiliere = f.NumFiliere
    WHERE s.NomSecteur = p_secteur
    GROUP BY f.NumFiliere, f.NomFiliere;
END$$

-- =========================================================
-- PARTIE C : REQUÊTES AVANCÉES
-- =========================================================

-- Q9 : filières ayant plus de 10 modules (HAVING)
DROP PROCEDURE IF EXISTS ps_filieres_plus_10_modules$$
CREATE PROCEDURE ps_filieres_plus_10_modules()
BEGIN
    SELECT f.NomFiliere, COUNT(p.NumModule) AS NombreModules
    FROM Filiere f
    JOIN Programme p ON p.NumFiliere = f.NumFiliere
    GROUP BY f.NumFiliere, f.NomFiliere
    HAVING COUNT(p.NumModule) > 10;
END$$

-- Q10 : notes d'un stagiaire avec le coefficient de sa filière
DROP PROCEDURE IF EXISTS ps_notes_stagiaire$$
CREATE PROCEDURE ps_notes_stagiaire(IN p_stagiaire INT)
BEGIN
    SELECT m.NumModule, m.NomModule, n.Note, p.Coefficient
    FROM Notation n
    JOIN Stagiaire s ON s.NumStagiaire = n.NumStagiaire
    JOIN Module m ON m.NumModule = n.NumModule
    JOIN Programme p ON p.NumModule = n.NumModule
                    AND p.NumFiliere = s.NumFiliere
    WHERE n.NumStagiaire = p_stagiaire;
END$$

-- Q11 : note d'un stagiaire dans un module (ou message si absente)
DROP PROCEDURE IF EXISTS ps_note_module_stagiaire$$
CREATE PROCEDURE ps_note_module_stagiaire(IN p_stagiaire INT, IN p_module INT)
BEGIN
    IF EXISTS (SELECT 1 FROM Notation
               WHERE NumStagiaire = p_stagiaire AND NumModule = p_module) THEN
        SELECT Note
        FROM Notation
        WHERE NumStagiaire = p_stagiaire AND NumModule = p_module;
    ELSE
        SELECT 'Aucune note enregistrée pour ce stagiaire et ce module' AS Message;
    END IF;
END$$

-- =========================================================
-- PARTIE D : RÈGLES MÉTIER
-- =========================================================

-- Q12 : ajouter une note avec vérifications (SIGNAL en cas d'erreur)
DROP PROCEDURE IF EXISTS ps_ajouter_note$$
CREATE PROCEDURE ps_ajouter_note(IN p_stagiaire INT, IN p_module INT, IN p_note DECIMAL(4,2))
BEGIN
    DECLARE v_filiere INT;

    -- 1) le stagiaire existe ?
    IF NOT EXISTS (SELECT 1 FROM Stagiaire WHERE NumStagiaire = p_stagiaire) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erreur : stagiaire inexistant';
    END IF;

    -- 2) le module existe ?
    IF NOT EXISTS (SELECT 1 FROM Module WHERE NumModule = p_module) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erreur : module inexistant';
    END IF;

    -- 3) le module appartient au programme de la filière du stagiaire ?
    SELECT NumFiliere INTO v_filiere
    FROM Stagiaire
    WHERE NumStagiaire = p_stagiaire;

    IF NOT EXISTS (SELECT 1 FROM Programme
                   WHERE NumFiliere = v_filiere AND NumModule = p_module) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Erreur : ce module ne fait pas partie du programme de la filière du stagiaire';
    END IF;

    -- 4) la note est valide (entre 0 et 20) ?
    IF p_note IS NULL OR p_note < 0 OR p_note > 20 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erreur : la note doit être comprise entre 0 et 20';
    END IF;

    -- 5) la note n'existe pas déjà ?
    IF EXISTS (SELECT 1 FROM Notation
               WHERE NumStagiaire = p_stagiaire AND NumModule = p_module) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erreur : une note existe déjà pour ce stagiaire et ce module';
    END IF;

    -- tout est correct : insertion
    INSERT INTO Notation (NumModule, NumStagiaire, Note)
    VALUES (p_module, p_stagiaire, p_note);

    SELECT 'Note ajoutée avec succès' AS Message;
END$$

-- Q13 : moyenne pondérée d'un stagiaire (paramètre OUT)
DROP PROCEDURE IF EXISTS ps_moyenne_stagiaire$$
CREATE PROCEDURE ps_moyenne_stagiaire(IN p_stagiaire INT, OUT p_moyenne DECIMAL(5,2))
BEGIN
    -- 1) le stagiaire existe ?
    IF NOT EXISTS (SELECT 1 FROM Stagiaire WHERE NumStagiaire = p_stagiaire) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erreur : stagiaire inexistant';
    END IF;

    -- 2) au moins une note ?
    IF NOT EXISTS (SELECT 1 FROM Notation WHERE NumStagiaire = p_stagiaire) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Erreur : aucune note enregistrée pour ce stagiaire';
    END IF;

    -- 3) Moyenne = Somme(Note x Coefficient) / Somme(Coefficient)
    SELECT ROUND(SUM(n.Note * p.Coefficient) / SUM(p.Coefficient), 2)
    INTO p_moyenne
    FROM Notation n
    JOIN Stagiaire s ON s.NumStagiaire = n.NumStagiaire
    JOIN Programme p ON p.NumModule = n.NumModule
                    AND p.NumFiliere = s.NumFiliere
    WHERE n.NumStagiaire = p_stagiaire;
END$$

-- =========================================================
-- PARTIE E : DÉFI
-- =========================================================

-- Q14 : modules présents dans TOUTES les filières d'un secteur
DROP PROCEDURE IF EXISTS ps_modules_communs_secteur$$
CREATE PROCEDURE ps_modules_communs_secteur(IN p_secteur VARCHAR(100))
BEGIN
    DECLARE v_nb_filieres INT;

    -- nombre de filières du secteur
    SELECT COUNT(*) INTO v_nb_filieres
    FROM Filiere f
    JOIN Secteur s ON s.CodSecteur = f.CodSecteur
    WHERE s.NomSecteur = p_secteur;

    -- un module est commun s'il apparaît dans autant de filières que le secteur en compte
    SELECT m.NumModule, m.NomModule
    FROM Module m
    JOIN Programme p ON p.NumModule = m.NumModule
    JOIN Filiere f ON f.NumFiliere = p.NumFiliere
    JOIN Secteur s ON s.CodSecteur = f.CodSecteur
    WHERE s.NomSecteur = p_secteur
    GROUP BY m.NumModule, m.NomModule
    HAVING COUNT(DISTINCT f.NumFiliere) = v_nb_filieres;
END$$

DELIMITER ;

-- =========================================================
-- APPELS DE TEST
-- =========================================================

-- Q1
CALL ps_lister_filieres();

-- Q2
CALL ps_nombre_filieres(@nb);
SELECT @nb AS NombreFilieres;

-- Q3
CALL ps_filieres_secteur('Digital et informatique');
CALL ps_filieres_secteur('Gestion et commerce');

-- Q4
CALL ps_stagiaires_avant_date('2005-01-01');

-- Q5
CALL ps_modules_filiere('Développement digital');

-- Q6
CALL ps_stagiaires_sans_note();

-- Q7
CALL ps_nombre_modules_filiere();

-- Q8
CALL ps_modules_par_secteur('Digital et informatique');

-- Q9
CALL ps_filieres_plus_10_modules();

-- Q10
CALL ps_notes_stagiaire(1001);

-- Q11 (cas avec note, puis sans note)
CALL ps_note_module_stagiaire(1001, 3);
CALL ps_note_module_stagiaire(1001, 1);

-- Q12 (cas valide, puis cas invalides : un à la fois)
CALL ps_ajouter_note(1001, 4, 15);      -- valide
CALL ps_ajouter_note(9999, 4, 15);      -- stagiaire inexistant
CALL ps_ajouter_note(1001, 99, 15);     -- module inexistant
CALL ps_ajouter_note(1001, 13, 15);     -- module hors programme (filière 101)
CALL ps_ajouter_note(1001, 6, 25);      -- note invalide
CALL ps_ajouter_note(1001, 2, 10);      -- note déjà existante

-- Q13 (cas valide, puis cas invalides)
CALL ps_moyenne_stagiaire(1001, @moy);
SELECT @moy AS Moyenne;
CALL ps_moyenne_stagiaire(9999, @moy);  -- stagiaire inexistant
CALL ps_moyenne_stagiaire(1004, @moy);  -- aucune note

-- Q14
CALL ps_modules_communs_secteur('Digital et informatique');
CALL ps_modules_communs_secteur('Gestion et commerce');