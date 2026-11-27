db = db.getSiblingDB("agro360_nosql");


// M01. Visitas offline pendientes o con error de sincronizacion (HU16)
db.registros_offline.find(
  { estado_sincronizacion: { $in: ["pendiente", "error"] } },
  { _id: 0, visita_id: 1, parcela_id: 1, estado_cultivo: 1, estado_sincronizacion: 1 }
).toArray();

// M02. Visitas con incidencias de severidad alta (>= 4) usando $elemMatch (HU11, HU25)
db.registros_offline.find(
  { incidencias: { $elemMatch: { severidad: { $gte: 4 } } } },
  { _id: 0, visita_id: 1, parcela_id: 1, "incidencias.nombre_comun": 1, "incidencias.severidad": 1 }
).toArray();

// M03. Visitas con recomendaciones tecnicas pendientes (HU13)
db.registros_offline.find(
  { "recomendaciones.estado": "pendiente" },
  { _id: 0, visita_id: 1, parcela_id: 1, "recomendaciones.descripcion": 1, "recomendaciones.fecha_limite": 1 }
).toArray();

// M04. Visitas offline que registran al menos una evidencia fotografica (HU12)
db.registros_offline.find(
  { "evidencias_foto.0": { $exists: true } },
  { _id: 0, visita_id: 1, parcela_id: 1, "evidencias_foto.ubicacion_archivo": 1 }
).toArray();

// M05. Parcelas con nivel de riesgo alto ordenadas por probabilidad descendente (HU26)
db.parcelas_resumen.find(
  { "ultima_prediccion.nivel_riesgo": "alto" },
  { _id: 0, codigo: 1, nombre: 1, sector: 1, "ultima_prediccion.probabilidad": 1, "ultima_prediccion.plaga_principal": 1 }
).sort({ "ultima_prediccion.probabilidad": -1 }).toArray();

// M06. Parcelas de cacao con area mayor o igual a 4 hectareas (HU24)
db.parcelas_resumen.find(
  { cultivo_actual: "Cacao", area_hectareas: { $gte: 4 } },
  { _id: 0, codigo: 1, nombre: 1, area_hectareas: 1, ubicacion: 1 }
).toArray();

// M07. Conteo de registros offline por estado de sincronizacion (HU16)
db.registros_offline.aggregate([
  { $group: { _id: "$estado_sincronizacion", total_visitas: { $sum: 1 } } },
  { $sort: { total_visitas: -1 } }
]).toArray();

// M08. Promedio de incidencia y severidad maxima por plaga detectada (HU25)
db.registros_offline.aggregate([
  { $unwind: "$incidencias" },
  {
    $group: {
      _id: "$incidencias.nombre_comun",
      detecciones: { $sum: 1 },
      promedio_incidencia: { $avg: "$incidencias.porcentaje_incidencia" },
      severidad_maxima: { $max: "$incidencias.severidad" }
    }
  },
  { $sort: { promedio_incidencia: -1 } }
]).toArray();

// M09. Total de parcelas y hectareas acumuladas por nivel de riesgo (HU26)
db.parcelas_resumen.aggregate([
  {
    $group: {
      _id: "$ultima_prediccion.nivel_riesgo",
      total_parcelas: { $sum: 1 },
      hectareas_totales: { $sum: "$area_hectareas" },
      probabilidad_promedio: { $avg: "$ultima_prediccion.probabilidad" }
    }
  },
  { $sort: { probabilidad_promedio: -1 } }
]).toArray();

// M10. Cantidad de visitas recientes almacenadas por parcela (HU14, HU24)
db.parcelas_resumen.aggregate([
  {
    $project: {
      _id: 0,
      codigo: 1,
      nombre: 1,
      cultivo_actual: 1,
      visitas_recientes: { $size: "$ultimas_visitas" }
    }
  },
  { $sort: { visitas_recientes: -1, codigo: 1 } }
]).toArray();