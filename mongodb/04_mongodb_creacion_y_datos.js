// Seleccionar o crear la base de datos no relacional
db = db.getSiblingDB("agro360_nosql");

// Limpiar colecciones previas si existieran
db.registros_offline.drop();
db.parcelas_resumen.drop();

// 1. Crear coleccion registros_offline con JSON Schema Validation (Embedded Document Pattern)
db.createCollection("registros_offline", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: [
        "visita_id",
        "organizacion_id",
        "parcela_id",
        "usuario_id",
        "fecha_hora",
        "estado_cultivo",
        "estado_sincronizacion"
      ],
      properties: {
        visita_id: { bsonType: "string", minLength: 1 },
        organizacion_id: { bsonType: "int", minimum: 1 },
        parcela_id: { bsonType: "int", minimum: 1 },
        usuario_id: { bsonType: "int", minimum: 1 },
        fecha_hora: { bsonType: "date" },
        estado_cultivo: { bsonType: "string", minLength: 1 },
        observaciones: { bsonType: "string" },
        ubicacion: {
          bsonType: "object",
          required: ["latitud", "longitud"],
          properties: {
            latitud: { bsonType: ["double", "decimal", "int"], minimum: -90, maximum: 90 },
            longitud: { bsonType: ["double", "decimal", "int"], minimum: -180, maximum: 180 }
          }
        },
        estado_sincronizacion: {
          enum: ["pendiente", "sincronizado", "error"]
        },
        incidencias: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["plaga_id", "porcentaje_incidencia", "severidad"],
            properties: {
              plaga_id: { bsonType: "int", minimum: 1 },
              nombre_comun: { bsonType: "string" },
              porcentaje_incidencia: { bsonType: ["double", "decimal", "int"], minimum: 0, maximum: 100 },
              severidad: { bsonType: "int", minimum: 1, maximum: 5 },
              observaciones: { bsonType: "string" }
            }
          }
        },
        evidencias_foto: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["ubicacion_archivo", "fecha_captura"],
            properties: {
              ubicacion_archivo: { bsonType: "string", minLength: 1 },
              fecha_captura: { bsonType: "date" },
              latitud: { bsonType: ["double", "decimal", "int"], minimum: -90, maximum: 90 },
              longitud: { bsonType: ["double", "decimal", "int"], minimum: -180, maximum: 180 }
            }
          }
        },
        recomendaciones: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["descripcion", "fecha_limite", "estado"],
            properties: {
              descripcion: { bsonType: "string", minLength: 1 },
              fecha_limite: { bsonType: "date" },
              estado: { enum: ["pendiente", "cumplida", "no_cumplida"] }
            }
          }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

// 2. Crear coleccion parcelas_resumen con JSON Schema Validation (Subset Pattern)
db.createCollection("parcelas_resumen", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: [
        "parcela_id",
        "organizacion_id",
        "codigo",
        "cultivo_actual",
        "area_hectareas",
        "ubicacion"
      ],
      properties: {
        parcela_id: { bsonType: "int", minimum: 1 },
        organizacion_id: { bsonType: "int", minimum: 1 },
        codigo: { bsonType: "string", minLength: 1 },
        nombre: { bsonType: "string" },
        sector: { bsonType: "string" },
        cultivo_actual: { bsonType: "string", minLength: 1 },
        area_hectareas: { bsonType: ["double", "decimal", "int"], minimum: 0, exclusiveMinimum: true },
        ubicacion: {
          bsonType: "object",
          required: ["latitud", "longitud"],
          properties: {
            latitud: { bsonType: ["double", "decimal", "int"], minimum: -90, maximum: 90 },
            longitud: { bsonType: ["double", "decimal", "int"], minimum: -180, maximum: 180 }
          }
        },
        ultimas_visitas: {
          bsonType: "array",
          maxItems: 5,
          items: {
            bsonType: "object",
            required: ["visita_id", "fecha_hora", "estado_cultivo"],
            properties: {
              visita_id: { bsonType: "string" },
              fecha_hora: { bsonType: "date" },
              estado_cultivo: { bsonType: "string" },
              total_incidencias: { bsonType: "int", minimum: 0 }
            }
          }
        },
        ultima_prediccion: {
          bsonType: "object",
          required: ["fecha_calculo", "nivel_riesgo", "probabilidad"],
          properties: {
            fecha_calculo: { bsonType: "date" },
            nivel_riesgo: { enum: ["bajo", "medio", "alto"] },
            probabilidad: { bsonType: ["double", "decimal", "int"], minimum: 0, maximum: 1 },
            plaga_principal: { bsonType: "string" }
          }
        }
      }
    }
  },
  validationLevel: "strict",
  validationAction: "error"
});

// Indices recomendados
db.registros_offline.createIndex({ organizacion_id: 1, estado_sincronizacion: 1 });
db.registros_offline.createIndex({ parcela_id: 1, fecha_hora: -1 });
db.parcelas_resumen.createIndex({ organizacion_id: 1, "ultima_prediccion.nivel_riesgo": 1 });

// 3. Carga de documentos en registros_offline (5 registros)
db.registros_offline.insertMany([
  {
    visita_id: "11111111-1111-1111-1111-111111111101",
    organizacion_id: NumberInt(1),
    parcela_id: NumberInt(1),
    usuario_id: NumberInt(3),
    fecha_hora: new Date("2026-08-10T08:30:00Z"),
    estado_cultivo: "Alerta fitosanitaria",
    observaciones: "Presencia de mazorcas con moniliasis en zona humeda.",
    ubicacion: { latitud: -7.17826, longitud: -76.72792 },
    estado_sincronizacion: "sincronizado",
    incidencias: [
      {
        plaga_id: NumberInt(1),
        nombre_comun: "Moniliasis del cacao",
        porcentaje_incidencia: 24.5,
        severidad: NumberInt(4),
        observaciones: "Foco concentrado en borde sur."
      }
    ],
    evidencias_foto: [
      {
        ubicacion_archivo: "s3://agro360-media/org1/p001/v1_monilia_01.jpg",
        fecha_captura: new Date("2026-08-10T08:35:00Z"),
        latitud: -7.17826,
        longitud: -76.72792
      }
    ],
    recomendaciones: [
      {
        descripcion: "Ejecutar remocion semanal de mazorcas enfermas y poda.",
        fecha_limite: new Date("2026-08-25T00:00:00Z"),
        estado: "cumplida"
      }
    ]
  },
  {
    visita_id: "11111111-1111-1111-1111-111111111102",
    organizacion_id: NumberInt(1),
    parcela_id: NumberInt(1),
    usuario_id: NumberInt(3),
    fecha_hora: new Date("2026-09-12T09:00:00Z"),
    estado_cultivo: "En recuperacion",
    observaciones: "Persiste foco leve de moniliasis tras lluvias.",
    ubicacion: { latitud: -7.17824, longitud: -76.72790 },
    estado_sincronizacion: "sincronizado",
    incidencias: [
      {
        plaga_id: NumberInt(1),
        nombre_comun: "Moniliasis del cacao",
        porcentaje_incidencia: 14.0,
        severidad: NumberInt(3),
        observaciones: "Reincidencia en mazorcas nuevas."
      }
    ],
    evidencias_foto: [
      {
        ubicacion_archivo: "s3://agro360-media/org1/p001/v2_monilia_02.jpg",
        fecha_captura: new Date("2026-09-12T09:10:00Z"),
        latitud: -7.17824,
        longitud: -76.72790
      }
    ],
    recomendaciones: [
      {
        descripcion: "Aplicar fungicida cuprico autorizado y abrir drenajes.",
        fecha_limite: new Date("2026-09-30T00:00:00Z"),
        estado: "cumplida"
      }
    ]
  },
  {
    visita_id: "11111111-1111-1111-1111-111111111103",
    organizacion_id: NumberInt(1),
    parcela_id: NumberInt(2),
    usuario_id: NumberInt(3),
    fecha_hora: new Date("2026-09-18T10:15:00Z"),
    estado_cultivo: "Moderado",
    observaciones: "Brote inicial de escoba de bruja en ramas superiores.",
    ubicacion: { latitud: -7.18411, longitud: -76.73155 },
    estado_sincronizacion: "pendiente",
    incidencias: [
      {
        plaga_id: NumberInt(2),
        nombre_comun: "Escoba de bruja",
        porcentaje_incidencia: 12.75,
        severidad: NumberInt(3),
        observaciones: "Brotes afectados en arboles mayores."
      }
    ],
    evidencias_foto: [
      {
        ubicacion_archivo: "s3://agro360-media/org1/p002/v3_escoba_01.jpg",
        fecha_captura: new Date("2026-09-18T10:22:00Z"),
        latitud: -7.18411,
        longitud: -76.73155
      }
    ],
    recomendaciones: [
      {
        descripcion: "Podar brotes con escoba de bruja y sellar cortes.",
        fecha_limite: new Date("2026-10-10T00:00:00Z"),
        estado: "pendiente"
      }
    ]
  },
  {
    visita_id: "11111111-1111-1111-1111-111111111105",
    organizacion_id: NumberInt(2),
    parcela_id: NumberInt(4),
    usuario_id: NumberInt(5),
    fecha_hora: new Date("2026-10-14T08:20:00Z"),
    estado_cultivo: "Alerta fitosanitaria",
    observaciones: "Alta humedad favorece mazorca negra en sector bajo.",
    ubicacion: { latitud: -6.48250, longitud: -76.36011 },
    estado_sincronizacion: "error",
    incidencias: [
      {
        plaga_id: NumberInt(4),
        nombre_comun: "Mazorca negra",
        porcentaje_incidencia: 28.0,
        severidad: NumberInt(5),
        observaciones: "Riesgo critico de propagacion."
      }
    ],
    evidencias_foto: [
      {
        ubicacion_archivo: "s3://agro360-media/org2/p004/v5_mazorca_01.jpg",
        fecha_captura: new Date("2026-10-14T08:30:00Z"),
        latitud: -6.48250,
        longitud: -76.36011
      }
    ],
    recomendaciones: [
      {
        descripcion: "Aplicar control preventivo contra Phytophthora.",
        fecha_limite: new Date("2026-10-25T00:00:00Z"),
        estado: "pendiente"
      }
    ]
  },
  {
    visita_id: "11111111-1111-1111-1111-111111111106",
    organizacion_id: NumberInt(1),
    parcela_id: NumberInt(1),
    usuario_id: NumberInt(3),
    fecha_hora: new Date("2026-10-28T08:50:00Z"),
    estado_cultivo: "Estable",
    observaciones: "Verificacion de recomendaciones y control de sombra.",
    ubicacion: { latitud: -7.178255, longitud: -76.727915 },
    estado_sincronizacion: "pendiente",
    incidencias: [
      {
        plaga_id: NumberInt(1),
        nombre_comun: "Moniliasis del cacao",
        porcentaje_incidencia: 6.2,
        severidad: NumberInt(2),
        observaciones: "Reduccion progresiva tras remocion."
      }
    ],
    evidencias_foto: [],
    recomendaciones: []
  }
]);

// 4. Carga de documentos en parcelas_resumen (4 documentos)
db.parcelas_resumen.insertMany([
  {
    parcela_id: NumberInt(1),
    organizacion_id: NumberInt(1),
    codigo: "P-001",
    nombre: "Parcela El Mirador",
    sector: "Sector Alto Huallaga",
    cultivo_actual: "Cacao",
    area_hectareas: 4.5,
    ubicacion: { latitud: -7.17825, longitud: -76.72791 },
    ultimas_visitas: [
      {
        visita_id: "11111111-1111-1111-1111-111111111106",
        fecha_hora: new Date("2026-10-28T08:50:00Z"),
        estado_cultivo: "Estable",
        total_incidencias: NumberInt(1)
      },
      {
        visita_id: "11111111-1111-1111-1111-111111111102",
        fecha_hora: new Date("2026-09-12T09:00:00Z"),
        estado_cultivo: "En recuperacion",
        total_incidencias: NumberInt(1)
      }
    ],
    ultima_prediccion: {
      fecha_calculo: new Date("2026-11-15T06:00:00Z"),
      nivel_riesgo: "alto",
      probabilidad: 0.87,
      plaga_principal: "Moniliasis del cacao"
    }
  },
  {
    parcela_id: NumberInt(2),
    organizacion_id: NumberInt(1),
    codigo: "P-002",
    nombre: "Parcela Santa Rosa",
    sector: "Sector Alto Huallaga",
    cultivo_actual: "Cacao",
    area_hectareas: 3.2,
    ubicacion: { latitud: -7.18412, longitud: -76.73154 },
    ultimas_visitas: [
      {
        visita_id: "11111111-1111-1111-1111-111111111103",
        fecha_hora: new Date("2026-09-18T10:15:00Z"),
        estado_cultivo: "Moderado",
        total_incidencias: NumberInt(1)
      }
    ],
    ultima_prediccion: {
      fecha_calculo: new Date("2026-11-15T06:00:00Z"),
      nivel_riesgo: "medio",
      probabilidad: 0.58,
      plaga_principal: "Escoba de bruja"
    }
  },
  {
    parcela_id: NumberInt(3),
    organizacion_id: NumberInt(1),
    codigo: "P-003",
    nombre: "Parcela Rio Claro",
    sector: "Sector Valle Pachiza",
    cultivo_actual: "Cafe",
    area_hectareas: 5.0,
    ubicacion: { latitud: -7.29103, longitud: -76.77482 },
    ultimas_visitas: [
      {
        visita_id: "11111111-1111-1111-1111-111111111104",
        fecha_hora: new Date("2026-10-05T07:45:00Z"),
        estado_cultivo: "Optimo",
        total_incidencias: NumberInt(1)
      }
    ],
    ultima_prediccion: {
      fecha_calculo: new Date("2026-11-15T06:00:00Z"),
      nivel_riesgo: "bajo",
      probabilidad: 0.21,
      plaga_principal: "Broca del cafe"
    }
  },
  {
    parcela_id: NumberInt(4),
    organizacion_id: NumberInt(2),
    codigo: "P-004",
    nombre: "Fundo Esperanza",
    sector: "Sector Bajo Mayo",
    cultivo_actual: "Cacao",
    area_hectareas: 8.5,
    ubicacion: { latitud: -6.48251, longitud: -76.36012 },
    ultimas_visitas: [
      {
        visita_id: "11111111-1111-1111-1111-111111111105",
        fecha_hora: new Date("2026-10-14T08:20:00Z"),
        estado_cultivo: "Alerta fitosanitaria",
        total_incidencias: NumberInt(1)
      }
    ],
    ultima_prediccion: {
      fecha_calculo: new Date("2026-11-15T06:00:00Z"),
      nivel_riesgo: "alto",
      probabilidad: 0.91,
      plaga_principal: "Mazorca negra"
    }
  }
]);

// Verificacion de carga
print("Colecciones creadas:", db.getCollectionNames());
print("Total registros_offline:", db.registros_offline.countDocuments());
print("Total parcelas_resumen:", db.parcelas_resumen.countDocuments());