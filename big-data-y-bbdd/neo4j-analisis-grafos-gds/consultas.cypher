// =========================================================
// 1. LIMPIEZA PREVIA Y CARGA DE DATOS
// =========================================================

// Eliminar todos los nodos y relaciones existentes
MATCH (n) DETACH DELETE (n);

// Comprobar si hay grafos GDS en memoria
CALL gds.graph.list()
YIELD graphName, nodeCount, relationshipCount
RETURN graphName AS Nombre_grafo, nodeCount AS num_Nodos, relationshipCount AS num_Aristas
ORDER BY Nombre_grafo ASC;

// Creación de nodos y relaciones iniciales
CREATE
    (Dolores:Usuario {nombre:"Dolores",apellidos:"Fuertes de Barriga"}),
    (Carmen:Usuario {nombre:"Carmen",apellidos:"O Pausia"}),
    (Diego:Usuario {nombre:"Diego",apellidos:"Norrea"}),
    (Luis:Usuario {nombre:"Luis",apellidos:"Ricardo Borriquero"}),
    (Armando:Usuario {nombre:"Armando",apellidos:"Bronca Segura"}),
    (Carmelo:Usuario {nombre:"Carmelo",apellidos:"Cotón Peludo"}),
    (Roberto:Usuario {nombre:"Roberto",apellidos:"Ro Sentado"}),
    (Aitor:Usuario {nombre:"Aitor",apellidos:"Tilla Francesa"}),
    (Borja:Usuario {nombre:"Borja",apellidos:"Món Serrano"}),

    (Dolores)-[:SIGUE]->(Carmen),
    (Dolores)-[:SIGUE]->(Diego),
    (Armando)-[:SIGUE]->(Luis),
    (Carmen)-[:SIGUE]->(Carmelo),
    (Luis)-[:SIGUE]->(Armando),
    (Carmelo)-[:SIGUE]->(Dolores),
    (Dolores)-[:SIGUE]->(Carmelo),
    (Carmen)-[:SIGUE]->(Dolores),
    (Carmelo)-[:SIGUE]->(Carmen),
    (Diego)-[:SIGUE]->(Luis),
    (Carmen)-[:SIGUE]->(Luis),
    (Carmelo)-[:SIGUE]->(Luis),
    (Dolores)-[:SIGUE]->(Luis),
    (Armando)-[:SIGUE]->(Dolores),
    (Roberto)-[:SIGUE]->(Aitor),
    (Borja)-[:SIGUE]->(Roberto);

// Punto 1: Añadir nuevo usuario conectado con Borja y Roberto
MATCH (b:Usuario {nombre: "Borja"}), (r:Usuario {nombre: "Roberto"})
CREATE (p:Usuario {nombre: "Patricia", apellidos: "López Sevilla"})
CREATE (p)-[:SIGUE]->(b)
CREATE (p)-[:SIGUE]->(r)
CREATE (r)-[:SIGUE]->(p);

// Visualizar grafo completo
MATCH p=()-[:SIGUE]->() RETURN p LIMIT 25;


// =========================================================
// 2. CREACIÓN DE SESIÓN Y GRAFO PROYECTADO (GDS)
// =========================================================

CALL gds.session.getOrCreate('sesion1','2GB');

// Sustituir 'TU_SESSION_ID' por el sessionId devuelto en el paso anterior
CALL gds.graph.project(
  'Grafo_1',
  'Usuario',
  'SIGUE',
  { sessionId: 'TU_SESSION_ID' }
)
YIELD graphName, nodeCount, relationshipCount
RETURN graphName, nodeCount, relationshipCount;


// =========================================================
// 3. MEDIDAS DE CENTRALIDAD
// =========================================================

// Punto 2: Centralidad de Grado (Seguidores / grado de entrada)
CALL gds.degree.stream('Grafo_1', { orientation: 'REVERSE' })
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).nombre AS Nombre, score AS Seguidores
ORDER BY Seguidores DESC, Nombre DESC;

// Punto 3: Intermediación (Betweenness)
CALL gds.betweenness.stream('Grafo_1')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).nombre AS Nombre, score AS Puntuacion
ORDER BY Puntuacion DESC, Nombre DESC;


// =========================================================
// 4. DETECCIÓN DE COMUNIDADES
// =========================================================

// Convertir relaciones a no dirigidas
CALL gds.graph.relationships.toUndirected(
  'Grafo_1',
  { relationshipType: 'SIGUE', mutateRelationshipType: 'SIGUE_UNDIRECTED' }
)
YIELD inputRelationships, relationshipsWritten
RETURN inputRelationships, relationshipsWritten;

// Punto 4: Conteo de Triángulos (Triangle Count)
CALL gds.triangleCount.stream(
  'Grafo_1',
  { relationshipTypes: ['SIGUE_UNDIRECTED'] }
)
YIELD nodeId, triangleCount
RETURN gds.util.asNode(nodeId).nombre AS Nombre,
       triangleCount AS Num_Triangulos
ORDER BY Num_Triangulos DESC;

// Punto 5: Componentes Fuertemente Conexas (SCC)
CALL gds.scc.stream('Grafo_1', {})
YIELD nodeId, componentId
RETURN gds.util.asNode(nodeId).nombre AS Nombre,
       componentId AS Componente
ORDER BY Componente DESC;


// =========================================================
// 5. PREDICCIÓN DE ENLACES
// =========================================================

// Punto 6: Vecinos Comunes (Luis y Dolores)
MATCH (p1:Usuario {nombre: 'Luis'})
MATCH (p2:Usuario {nombre: 'Dolores'})
RETURN gds.linkprediction.commonNeighbors(p1, p2) AS num_Vec_Comunes;

// Punto 7a: Asignación de Recursos (Luis y Dolores)
MATCH (p1:Usuario {nombre: 'Luis'})
MATCH (p2:Usuario {nombre: 'Dolores'})
RETURN gds.linkprediction.resourceAllocation(p1, p2) AS Puntuacion;

// Punto 7b: Asignación de Recursos (Carmelo y Aitor)
MATCH (p1:Usuario {nombre: 'Carmelo'})
MATCH (p2:Usuario {nombre: 'Aitor'})
RETURN gds.linkprediction.resourceAllocation(p1, p2) AS Puntuacion;