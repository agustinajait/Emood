-- ============================================================
-- E-Mood — Caída del webhook de Umbral 0 el 10 y 11 de noviembre
-- ============================================================
-- Ningún prestador de Umbral 0 tiene presente certificado el 10 ni
-- el 11/11 (0 duplas ese día, contra 7-13 en cualquier otro día
-- hábil del mes) -- fue una caída puntual, no feriado (el 23/11 sí
-- fue feriado real y se deja sin tocar).
--
-- Se recupera para todo módulo que tenga presente certificado tanto
-- el 9/11 como el 12/11 (los días hábiles que encierran la caída) --
-- se asume que también trabajó el 10 y el 11 y solo falló el aviso.
-- ============================================================

do $$
declare
  v_org_id uuid := 'a9995322-b033-4469-8f05-c7c057a539ce';
  v_modulo record;
  v_ciclo_id text;
  v_item_id text;
  v_fecha date;
  v_fechas date[] := array['2026-11-10','2026-11-11'];
  v_nota text := 'Backfill — caída del webhook el 10 y 11/11, confirmado que trabajó el día anterior y el posterior';
begin
  for v_modulo in
    select distinct ma.id as modulo_asignado_id
    from public.hh_modulos_asignados ma
    join public.hh_servicios s on s.id = ma.servicio_id
    where s.titulo ilike '%umbral%'
      and exists (select 1 from public.hh_certificaciones c where c.modulo_asignado_id = ma.id and c.fecha = '2026-11-09')
      and exists (select 1 from public.hh_certificaciones c where c.modulo_asignado_id = ma.id and c.fecha = '2026-11-12')
  loop
    select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = v_modulo.modulo_asignado_id and periodo = '2026-11';
    if v_ciclo_id is null then continue; end if;

    foreach v_fecha in array v_fechas loop
      if exists (select 1 from public.hh_certificaciones where modulo_asignado_id = v_modulo.modulo_asignado_id and fecha = v_fecha) then
        continue;
      end if;

      insert into public.hh_certificaciones
        (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, nota, hora_in, hora_out, created_at)
      values
        (replace(gen_random_uuid()::text,'-',''), v_org_id, v_modulo.modulo_asignado_id, v_ciclo_id, v_fecha, 1, v_nota,
         v_fecha::timestamptz + interval '9 hours', v_fecha::timestamptz + interval '13 hours', now());

      select id into v_item_id from public.hh_modulo_items
        where ciclo_id = v_ciclo_id and tipo = 'jornada' and estado <> 'aprobado'
        order by created_at asc limit 1;

      if v_item_id is not null then
        update public.hh_modulo_items
          set hora_inicio = v_fecha::timestamptz + interval '9 hours',
              hora_cierre = v_fecha::timestamptz + interval '13 hours',
              evidencia_nota = v_nota,
              estado = 'aprobado',
              updated_at = now()
          where id = v_item_id;
      end if;
    end loop;

    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now()
        where id = v_ciclo_id and estado = 'en_progreso';
    end if;
  end loop;
end $$;

-- Verificación: debería mostrar 10 y 11/11 con varias duplas cada uno
select cert.fecha, count(distinct ma.codigo_externo) as duplas_con_presente
from public.hh_certificaciones cert
join public.hh_modulos_asignados ma on ma.id = cert.modulo_asignado_id
join public.hh_servicios s on s.id = ma.servicio_id
where s.titulo ilike '%umbral%' and cert.fecha in ('2026-11-10','2026-11-11')
group by cert.fecha
order by cert.fecha;
