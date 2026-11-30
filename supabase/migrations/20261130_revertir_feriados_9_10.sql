-- ============================================================
-- E-Mood — El 9 y el 10 de noviembre fueron feriados (no una caída
-- del webhook como el 11) — hay que sacar lo que quedó certificado
-- esos dos días por error.
-- ============================================================

begin;

-- 1) Borrar las certificaciones del 9 y 10/11 de todo Umbral 0
delete from public.hh_certificaciones cert
using public.hh_modulos_asignados ma, public.hh_servicios s
where cert.modulo_asignado_id = ma.id
  and ma.servicio_id = s.id
  and s.titulo ilike '%umbral%'
  and cert.fecha in ('2026-11-09','2026-11-10');

-- 2) Revertir a "pendiente" los ítems de jornada que se habían
--    marcado aprobados para esos dos días
update public.hh_modulo_items mi
set estado = 'pendiente', hora_inicio = null, hora_cierre = null, evidencia_nota = null, updated_at = now()
from public.hh_modulo_ciclos mc, public.hh_modulos_asignados ma, public.hh_servicios s
where mi.ciclo_id = mc.id
  and mc.modulo_asignado_id = ma.id
  and ma.servicio_id = s.id
  and s.titulo ilike '%umbral%'
  and mi.tipo = 'jornada'
  and mi.estado = 'aprobado'
  and date(mi.hora_cierre) in ('2026-11-09','2026-11-10');

-- 3) Si algún ciclo había pasado a "completado" solo por estos
--    ítems, se revierte a "en_progreso"
update public.hh_modulo_ciclos mc
set estado = 'en_progreso', updated_at = now()
where mc.estado = 'completado'
  and exists (select 1 from public.hh_modulo_items mi where mi.ciclo_id = mc.id and mi.estado <> 'aprobado')
  and exists (
    select 1 from public.hh_modulos_asignados ma join public.hh_servicios s on s.id = ma.servicio_id
    where ma.id = mc.modulo_asignado_id and s.titulo ilike '%umbral%'
  );

commit;

-- Verificación: todas las duplas deberían bajar en 2 (o en 1 las que
-- no tenían el 9) contra la tabla anterior, y seguir siendo simétricas
-- entre integrantes de la misma dupla
select s.titulo as servicio, ma.codigo_externo as dupla, p.nombre, p.apellido,
  (select count(*) from public.hh_certificaciones c where c.modulo_asignado_id = ma.id) as dias_certificados
from public.hh_modulos_asignados ma
join public.hh_servicios s on s.id = ma.servicio_id
join public.hh_prestadores p on p.id = ma.prestador_id
where s.titulo ilike '%umbral%' and coalesce(ma.codigo_externo,'') <> '' and ma.estado = 'en_progreso'
order by s.titulo, ma.codigo_externo, p.apellido;
