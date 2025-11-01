/*==============================================================*/
/* Nom de SGBD :  MySQL 5.0                                     */
/* Date de création :  30/08/2025 17:38:59                      */
/*==============================================================*/


drop table if exists DIM_ACTEUR;

drop table if exists DIM_CATEGORIE;

drop table if exists DIM_GEOGRAPHIE;

drop table if exists DIM_TEMPS;

drop table if exists FAITS_CASTING;

drop table if exists FAITS_LOCATION;

/*==============================================================*/
/* Table : DIM_ACTEUR                                           */
/*==============================================================*/
create table DIM_ACTEUR
(
   ACTOR_ID             smallint not null,
   FIRST_NAME           varchar(45),
   LAST_NAME            varchar(45),
   primary key (ACTOR_ID)
);

/*==============================================================*/
/* Table : DIM_CATEGORIE                                        */
/*==============================================================*/
create table DIM_CATEGORIE
(
   CATEGORY_ID          int not null,
   NAME                 varchar(25),
   primary key (CATEGORY_ID)
);

/*==============================================================*/
/* Table : DIM_GEOGRAPHIE                                       */
/*==============================================================*/
create table DIM_GEOGRAPHIE
(
   VILLE_               char(35),
   DISTRICT_            char(20),
   PAYS_                char(50),
   REGION_              char(26),
   CONTINENT            varchar(25),
   GEOGRAPHY_ID         int not null  AUTO_INCREMENT,
   primary key (GEOGRAPHY_ID)
);

/*==============================================================*/
/* Table : DIM_TEMPS                                            */
/*==============================================================*/
create table DIM_TEMPS
(
   DATE_ID              int not null,
   DATE                 datetime,
   JOUR                 int,
   MOIS                 int,
   TRIMESTRE            int,
   ANNEE                smallint,
   primary key (DATE_ID)
);

/*==============================================================*/
/* Table : FAITS_CASTING                                        */
/*==============================================================*/
create table FAITS_CASTING
(
   CATEGORY_ID          int not null,
   ACTOR_ID             smallint not null,
   NB_FILMS             int
);

/*==============================================================*/
/* Table : FAITS_LOCATION                                       */
/*==============================================================*/
create table FAITS_LOCATION
(
   CATEGORY_ID          int not null,
   GEOGRAPHY_ID         int not null,
   DATE_ID              int not null,
   ACTOR_ID             smallint not null,
   NB_LOCATIONS         int,
   MONTANT_TOTAL        decimal
);

alter table FAITS_CASTING add constraint FK_DIM_ACTEUR_FAITS_CASTING foreign key (ACTOR_ID)
      references DIM_ACTEUR (ACTOR_ID) on delete restrict on update restrict;

alter table FAITS_CASTING add constraint FK_DIM_CATEGORIE_FAITS_CASTING foreign key (CATEGORY_ID)
      references DIM_CATEGORIE (CATEGORY_ID) on delete restrict on update restrict;

alter table FAITS_LOCATION add constraint FK_ASSOCIATION_7 foreign key (CATEGORY_ID)
      references DIM_CATEGORIE (CATEGORY_ID) on delete restrict on update restrict;

alter table FAITS_LOCATION add constraint FK_DIM_ACTEUR foreign key (ACTOR_ID)
      references DIM_ACTEUR (ACTOR_ID) on delete restrict on update restrict;

alter table FAITS_LOCATION add constraint FK_DIM_GEOGRAPHIE_FAITS_LOCATION foreign key (GEOGRAPHY_ID)
      references DIM_GEOGRAPHIE (GEOGRAPHY_ID) on delete restrict on update restrict;

alter table FAITS_LOCATION add constraint FK_DIM_TEMPS_FAITS_LOCATION foreign key (DATE_ID)
      references DIM_TEMPS (DATE_ID) on delete restrict on update restrict;

