/*
ETML
Créé par: Aurélien Giauque
Créé le: 10.12.2026
Version du : 26.12.2026
*/

DROP DATABASE IF EXISTS db_velocity;
CREATE DATABASE db_velocity CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_velocity;

CREATE TABLE t_usager(
   usager_id INT NOT NULL AUTO_INCREMENT,
   nom_usager VARCHAR(50) NOT NULL,
   prenom_usager VARCHAR(50) NOT NULL,
   email_usager VARCHAR(100) NOT NULL,
   telephone_usager VARCHAR(20) NOT NULL,
   abonnement_usager ENUM('PASS STANDARD','LAUSANNE RIDER','CAMPUS STUDENT') NOT NULL,
   date_inscription_usager DATE NOT NULL,
   solde_prepaye_usager DECIMAL(6,2) NOT NULL,
   statut_compte_usager ENUM('Actif','Suspendu') NOT NULL,
   PRIMARY KEY(usager_id),
   CONSTRAINT uq_email_usager UNIQUE(email_usager),
   CONSTRAINT ck_solde_usager CHECK(solde_prepaye_usager >= -20)
);

CREATE TABLE t_type_vehicule(
   type_vehicule_id INT NOT NULL AUTO_INCREMENT,
   genre_vehicule ENUM('Vélo mécanique', 'Vélo électrique (VAE)', 'Trottinette électrique') NOT NULL,
   tarif_vehicule DECIMAL(3,2) NOT NULL,
   deblocage_vehicule DECIMAL(3,2) NOT NULL,
   autonomie_vehicule SMALLINT(2),
   vitesse_vehicule SMALLINT(2) NOT NULL,
   PRIMARY KEY(type_vehicule_id)
);


CREATE TABLE t_station(
   station_id INT NOT NULL AUTO_INCREMENT,
   nom_station VARCHAR(50) NOT NULL,
   code_station VARCHAR(8) NOT NULL,
   rue_station VARCHAR(200) NOT NULL,
   numero_rue_station VARCHAR(10) NOT NULL,
   code_postal_station VARCHAR(4) NOT NULL,
   localite_station VARCHAR(50) NOT NULL,
   latitude DECIMAL(9,6) NOT NULL,
   longitude DECIMAL(9,6) NOT NULL,
   capacite_station TINYINT(3) NOT NULL,
   PRIMARY KEY(station_id),
   CONSTRAINT uq_code_station UNIQUE(code_station)
);

CREATE TABLE t_borne(
   borne_id INT NOT NULL AUTO_INCREMENT,
   numero_borne TINYINT(3) NOT NULL,
   etat_borne ENUM('Libre', 'Occupée', 'Hors service') NOT NULL,
   station_fk INT NOT NULL,
   PRIMARY KEY(borne_id),
   CONSTRAINT fk_station_borne FOREIGN KEY (station_fk) REFERENCES t_station(station_id) ON DELETE CASCADE ON UPDATE CASCADE
);


CREATE TABLE t_vehicule(
   vehicule_id INT NOT NULL AUTO_INCREMENT,
   matricule_vehicule VARCHAR(7) NOT NULL,
   mise_en_service_vehicule DATE NOT NULL,
   kilometrage_vehicule DECIMAL(15,3) NOT NULL,
   pourcentage_batterie SMALLINT(3),
   etat_vehicule ENUM('Disponible','En_charge','En_course','En_panne','En_maintenance') NOT NULL,
   type_vehicule_fk INT NOT NULL,
   borne_fk INT NULL,
   PRIMARY KEY(vehicule_id),
   CONSTRAINT uq_matricule_vehicule UNIQUE(matricule_vehicule),
   CONSTRAINT fk_type_vehicule FOREIGN KEY (type_vehicule_fk) REFERENCES t_type_vehicule(type_vehicule_id) ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT fk_borne_vehicule FOREIGN KEY (borne_fk) REFERENCES t_borne(borne_id) ON DELETE SET NULL ON UPDATE CASCADE,
   CONSTRAINT cq_batterie_vehicule CHECK(pourcentage_batterie BETWEEN 0 AND 100)
);

CREATE TABLE t_technicien(
   technicien_id INT NOT NULL AUTO_INCREMENT,
   nom_technicien VARCHAR(50) NOT NULL,
   prenom_technicien VARCHAR(50) NOT NULL,
   telephone_technicien VARCHAR(20) NOT NULL,
   specialite_technicien ENUM('Batteries','Mecanique','Electronique','Polyvalent') NOT NULL,
   PRIMARY KEY(technicien_id)
);

CREATE TABLE t_ticket(
   ticket_id INT NOT NULL AUTO_INCREMENT,
   date_heure_debut_ticket DATETIME NOT NULL,
   date_heure_fin_ticket DATETIME,
   cout_pieces_ticket DECIMAL(6,2) NULL,
   motif_ticket ENUM('Recharge_Batterie','Crevaison','Freinage','Revision_Periodique', 'Remplacement_Piece') NOT NULL,
   compte_rendu_ticket VARCHAR(2000) NULL,
   vehicule_fk INT NOT NULL,
   usager_fk INT,
   technicien_fk INT NOT NULL,
   PRIMARY KEY (ticket_id),
   CONSTRAINT fk_vehicule_ticket FOREIGN KEY (vehicule_fk) REFERENCES t_vehicule(vehicule_id) ON DELETE CASCADE ON UPDATE CASCADE,
   CONSTRAINT fk_usager_ticket FOREIGN KEY (usager_fk) REFERENCES t_usager(usager_id) ON DELETE SET NULL ON UPDATE CASCADE,
   CONSTRAINT fk_technicien_ticket FOREIGN KEY (technicien_fk) REFERENCES t_technicien(technicien_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE t_date_depart(
   jjmmaaaa_hhmm DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
   PRIMARY KEY(jjmmaaaa_hhmm)
);

CREATE TABLE t_trajet(
   usager_fk INT NOT NULL,
   jjmmaaaa_hhmm DATETIME NOT NULL,
   trajet_id INT NOT NULL,
   date_heure_fin_trajet DATETIME,
   distance_trajet DECIMAL(6,2),
   statut_trajet ENUM('En_cours', 'Termine', 'Annule', 'Litige') NOT NULL,
   borne_fin_fk INT,
   borne_depart_fk INT NOT NULL,
   vehicule_fk INT NOT NULL,
   PRIMARY KEY(usager_fk, jjmmaaaa_hhmm, trajet_id),
   CONSTRAINT fk_usager_trajet FOREIGN KEY (usager_fk) REFERENCES t_usager(usager_id) ON DELETE RESTRICT ON UPDATE CASCADE,
   CONSTRAINT fk_date_trajet FOREIGN KEY (jjmmaaaa_hhmm) REFERENCES t_date_depart(jjmmaaaa_hhmm) ON DELETE CASCADE ON UPDATE CASCADE,
   CONSTRAINT fk_borne_depart_trajet FOREIGN KEY (borne_depart_fk) REFERENCES t_borne(borne_id) ON DELETE CASCADE ON UPDATE CASCADE,
   CONSTRAINT fk_borne_fin_trajet FOREIGN KEY (borne_fin_fk) REFERENCES t_borne(borne_id) ON DELETE CASCADE ON UPDATE CASCADE,
   CONSTRAINT fk_vehicule_trajet FOREIGN KEY (vehicule_fk) REFERENCES t_vehicule(vehicule_id) ON DELETE CASCADE ON UPDATE CASCADE
);