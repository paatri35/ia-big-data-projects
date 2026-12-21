// =========================================================
// PRÁCTICA 8 - NEO4J III: CONSULTAS AVANZADAS (SHAKESPEARE)
// =========================================================

// ---------------------------------------------------------
// 1. LIMPIEZA PREVIA Y CARGA DE DATOS
// ---------------------------------------------------------
MATCH (n) DETACH DELETE (n);

CREATE
    (shakespeare:Author {firstname:'William', lastname:'Shakespeare'}),
    (juliusCaesar:Play {title:'Julius Caesar'}),
    (shakespeare)-[:WROTE_PLAY {year:1599}]->(juliusCaesar),
    (theTempest:Play {title:'The Tempest'}),
    (shakespeare)-[:WROTE_PLAY {year:1610}]->(theTempest),
    (rsc:Company {name:'RSC'}),
    (production1:Production {name:'Julius Caesar'}),
    (rsc)-[:PRODUCED]->(production1),
    (production1)-[:PRODUCTION_OF]->(juliusCaesar),
    (performance1:Performance {date:20120729}),
    (performance1)-[:PERFORMANCE_OF]->(production1),
    (production2:Production {name:'The Tempest'}),
    (rsc)-[:PRODUCED]->(production2),
    (production2)-[:PRODUCTION_OF]->(theTempest),
    (performance2:Performance {date:20061121}),
    (performance2)-[:PERFORMANCE_OF]->(production2),
    (performance3:Performance {date:20120730}),
    (performance3)-[:PERFORMANCE_OF]->(production1),
    (billy:User {name:'Billy'}),
    (review:Review {rating:5, review:'This was awesome!'}),
    (billy)-[:WROTE_REVIEW]->(review),
    (review)-[:RATED]->(performance1),
    (theatreRoyal:Venue {name:'Theatre Royal'}),
    (performance1)-[:VENUE]->(theatreRoyal),
    (performance2)-[:VENUE]->(theatreRoyal),
    (performance3)-[:VENUE]->(theatreRoyal),
    (greyStreet:Street {name:'Grey Street'}),
    (theatreRoyal)-[:STREET]->(greyStreet),
    (newcastle:City {name:'Newcastle'}),
    (greyStreet)-[:CITY]->(newcastle),
    (tyneAndWear:County {name:'Tyne and Wear'}),
    (newcastle)-[:COUNTY]->(tyneAndWear),
    (england:Country {name:'England'}),
    (tyneAndWear)-[:COUNTRY]->(england),
    (stratford:City {name:'Stratford upon Avon'}),
    (stratford)-[:COUNTRY]->(england),
    (rsc)-[:BASED_IN]->(stratford),
    (shakespeare)-[:BORN_IN]->(stratford);

// Visualizar grafo completo con relaciones
MATCH p=()-->() RETURN p;


// ---------------------------------------------------------
// 2. CONSULTAS RESUELTAS Y CREACIÓN DE CONSULTAS
// ---------------------------------------------------------

// Punto 2: Número de representaciones en Newcastle de obras de Shakespeare (count + ORDER BY)
MATCH (teatro:Venue {name: 'Theatre Royal'}),
      (localidad:City {name: 'Newcastle'}),
      (escritor:Author {lastname: 'Shakespeare'}),
      (localidad)<-[:STREET|CITY*1..2]-(teatro)<-[:VENUE]-()-[p:PERFORMANCE_OF]->()-[:PRODUCTION_OF]->(obra)<-[:WROTE_PLAY]-(escritor)
RETURN DISTINCT obra.title AS Titulo, count(p) AS num_repres
ORDER BY num_repres;

// Punto 3: Ciudades del condado de 'Tyne and Wear' en 'England'
MATCH (ciudad:City)-[:COUNTY]->(:County {name: 'Tyne and Wear'})-[:COUNTRY]->(:Country {name: 'England'})
RETURN ciudad.name AS Ciudad;

// Punto 4: Fecha mayor, menor y número de representaciones en 'Newcastle'
MATCH (p:Performance)-[:VENUE]->(:Venue)-[:STREET|CITY*1..2]->(:City {name: 'Newcastle'})
WITH max(p.date) AS fecha_mayor, min(p.date) AS fecha_menor, count(p) AS num_representaciones
RETURN fecha_mayor, fecha_menor, num_representaciones;

// Punto 5: Lista mediante COLLECT con condado, título de la obra y fecha en 'England'
MATCH (pais:Country {name: 'England'})<-[:COUNTRY]-(condado:County)<-[:COUNTY]-(:City)<-[:CITY]-(:Street)<-[:STREET]-(:Venue)<-[:VENUE]-(p:Performance)-[:PERFORMANCE_OF]->(:Production)-[:PRODUCTION_OF]->(obra:Play)
RETURN collect({Condado: condado.name, Obra: obra.title, Fecha: p.date}) AS Lista_Representaciones;

// Punto 6: Obras y número de representaciones de aquellas comentadas por 'Billy'
// Nota: la relación real entre Review y Performance en el dataset es :RATED
MATCH (:User {name: 'Billy'})-[:WROTE_REVIEW]->(:Review)-[:RATED]->(:Performance)-[:PERFORMANCE_OF]->(prod:Production)-[:PRODUCTION_OF]->(obra:Play)
WITH DISTINCT obra, prod
MATCH (perf:Performance)-[:PERFORMANCE_OF]->(prod)
RETURN obra.title AS Obra, count(perf) AS NumeroDeRepresentaciones;