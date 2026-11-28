/* R1a:
1FN(atomicidad): No cumple porque idiomas tiene por decirlo asi, una lista o conjunto de datos ( español e ingles) en una sola celda;
como cada dato es diferente/ tiene un significado propio para el sistema. Esa celda puede y debe ser dividida en valores individuales,
cada uno en su fila, por ende no es un dato atomico; generando dificultades para realizar consultas o actualizaciones.

2FN(dependencias parciales): No cumple,la clave primaria es compuesta, esta compuesta por varios atributos de la misma tabla (IdInterprete, IdCancion)
donde NombreInterprete,IdPais y Pais solo dependen de IdInterprete, y TituloCancion e Idiomas solo dependen de IdCancion,por ende son dependencias
parciales,porque no dependen de la clave completa;solo Ritmo depende de ambas partes.Por ende para poder cumplir, todos los atributos no clave deben 
depender de la clave primaria completa, ya que si no dependen todos, los datos que no cumplen se repiten en muchas filas, generando redundancia y
anomalias en al información.

3FN (dependencias transitivas): No cumple, el atributo Pais es no clave y depende de IdPais, que a su vez es otro atributo no clave, que depende 
de IdInterprete (IdInterprete > IdPais > Pais). Es una dependencia transitiva, porque Pais no depende directamente de la clave primaria sino a través
de otro atributo no clave. Para cumplir la 3FN, todo atributo no clave debe depender directamente de la clave primaria, no de otro atributo no clave. 
De lo contrario, se repiten datos, como el nombre del país en cada intérprete, generando redundancia y anomalias en al información.

BCNF: No cumple, la BCNF exige que todo determinante sea llave de la tabla. Un determinante es la columna que permite averiguarel valor de otras.
IdInterprete, IdCancion e IdPais son determinantes, ya que con IdInterprete se puede encontrar el NombreInterprete y el IdPais; con IdCancion 
encontramos TituloCancion e Idiomas; con IdPais encontramos  Pais. IdInterprete e IdCancion forman la clave compuesta de la tabla,pero cada uno por
si solo es una parte  de ella. pero IdPais es un atributo no una clave. Solo (IdInterprete, IdCancion) es clave compuesta.Por lo tanto, existen
determinantes que no son llave y la tabla no cumple la BCNF. Para solucionarlo se debe sacar el determinante que no es llave junto a lo que determina,
y crear su propia tabla dondesea la clave primaria de esa tabla.

4FN y 5FN: No cumple ya que las formas normales son acumulativas: para cumplir la 4FN y la 5FN, la tabla debe cumplir antes con la 1FN, 2FN, 3FN y BCNF.
Como la tabla incumple las anteriores, tampoco cumple la 4FN ni la 5FN. 
*/


/* R1b:

Como se normaliza la tabla ArtistaCancion,dividiendolo en diferentes tablas, al final no queda una tabla en concreto llamada ArtistaCancion */

create table Pais(
    IdPais int identity(1,1) primary key,
    Nombre nvarchar(40) not null
);

create table Ritmo(
    IdRitmo int identity(1,1) primary key,
    Ritmo nvarchar(50) not null
);

create table Idiomas(
    IdIdioma int identity(1,1) primary key,
    Idioma nvarchar(40) not null
);

create table Interprete(
    IdInterprete int identity(1,1) primary key,
    Nombre nvarchar(50) not null,
    IdPais int not null references Pais (IdPais)
);

create table Cancion(
    IdCancion int identity(1,1) primary key,
    Titulo nvarchar(50) not null
);

create table CancionIdioma(
    IdCancion int not null references Cancion (IdCancion),
    IdIdioma int not null references Idiomas (IdIdioma),
    constraint pkCancionIdioma primary key (IdCancion, IdIdioma)
);

create table Interpretacion(
    IdInterpretacion int identity(1,1) primary key,
    IdInterprete int not null references Interprete (IdInterprete),
    IdCancion int not null references Cancion (IdCancion),
    IdRitmo int not null references Ritmo (IdRitmo),
    constraint unInterpretacion unique (IdInterprete, IdCancion)
);


/* R2:

La tabla Grabacion si cumple en BCNF. La BCNF exige que todo determinante sea llave de la tabla. La clave primaria de la tabla es compuesta, por 
IdInterpretacion, IdAlbum, IdFormato, y la tabla no tiene mas atributos fuera de esta clave. IdInterpretacion, IdAlbum e IdFormato por separado 
no determinan a ninguna otra columna, porque una interpretación puede estar en varios álbumes y formatos,por lo cual tienen muchas 
interpretaciones, por ende no señalan por separado a una unica columna a la vez,por lo cual no hay una unica solución, concluyendo que no determinan
a niguna columna. La única dependencia es la de la clave completa consigo misma. La regla de que en un mismo álbum, una interpretación solo existe 
una vez por formato, hace que no se repitan combinaciones, por eso dInterpretacion, IdAlbum e IdFormato es la clave compuesta de esa tabla. Como el
único determinante es la clave compuesta,se puede afirma que todo determinante tiene su llave,por ende no hace falta reestructurar. 
*/

/* R3a:

La tabla no cumple la 4FN. Una interpretación se promueve en varias plataformas y en varios países, y las dos cosas son independientes entre sí. Por
eso cada plataforma se repite por cada país, generando redundancia y anomalías en la información. Esto es una dependencia multivalorada:
IdInterpretacion >> IdPlataforma e IdInterpretacion >> IdPais. Su determinante, IdInterpretacion, no es clave de la tabla, porque por sí sola se
repite en varias filas y no identifica cada fila, aunque determina conjuntos de plataformas y de países. La clave es compuesta: 
son las tres columnas juntas. Por lo cual como existe una dependencia multivalorada cuyo determinante no es clave, no cumple la 4FN.
*/

-- R3b:

create table Plataforma (
    IdPlataforma int identity(1,1) primary key,
    Nombre nvarchar(50) not null
);

create table PromocionPlataforma (
    IdInterpretacion int not null references Interpretacion (IdInterpretacion),
    IdPlataforma int not null references Plataforma (IdPlataforma),
    constraint pkPromocionPlataforma primary key (IdInterpretacion, IdPlataforma)
);

create table PromocionPais (
    IdInterpretacion int not null references Interpretacion (IdInterpretacion),
    IdPais int not null references Pais (IdPais),
    constraint pkPromocionPais primary key (IdInterpretacion, IdPais)
);

