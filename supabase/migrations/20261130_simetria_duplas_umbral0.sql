-- ============================================================
-- E-Mood — Simetrizar los presentes certificados dentro de cada
-- dupla de Umbral 0
-- ============================================================
-- Una dupla la certifica un solo aviso de presente, así que los dos
-- integrantes deberían tener exactamente los mismos días marcados.
-- Pero si uno de los dos módulos se creó/corrigió más tarde que el
-- otro (como pasó con Rocío, recién activa en Turno 1 desde el
-- 12/11 aunque su pareja Marina ya certificaba desde el 5/11), el
-- integrante "más nuevo" queda con menos días aunque en la realidad
-- haya trabajado los mismos que su pareja.
--
-- Por cada dupla (mismo servicio + código externo) con más de un
-- integrante, se toma la UNIÓN de días certificados entre todos sus
-- integrantes y se completa a cada uno el día que le falte.
-- ============================================================

do $$
declare
  v_org_id uuid := 'a9995322-b033-4469-8f05-c7c057a539ce';
  v_dupla record;
  v_miembro record;
  v_fecha date;
  v_ciclo_id text;
  v_item_id text;
  v_nota text;
begin
  for v_dupla in
    select s.id as servicio_id, ma.codigo_externo
    from public.hh_modulos_asignados ma
    join public.hh_servicios s on s.id = ma.servicio_id
    where s.titulo ilike '%umbral%' and coalesce(ma.codigo_externo,'') <> '' and ma.estado = 'en_progreso'
    group by s.id, ma.codigo_externo
    having count(distinct ma.id) > 1
  loop
    -- Unión de fechas certificadas por cualquier integrante de esta dupla
    for v_fecha in
      select distinct cert.fecha
      from public.hh_certificaciones cert
      join public.hh_modulos_asignados ma on ma.id = cert.modulo_asignado_id
      where ma.servicio_id = v_dupla.servicio_id and ma.codigo_externo = v_dupla.codigo_externo
    loop
      -- A cada integrante de la dupla que le falte esa fecha, se la completamos
      for v_miembro in
        select ma.id as modulo_asignado_id
        from public.hh_modulos_asignados ma
        where ma.servicio_id = v_dupla.servicio_id and ma.codigo_externo = v_dupla.codigo_externo
          and not exists (select 1 from public.hh_certificaciones c where c.modulo_asignado_id = ma.id and c.fecha = v_fecha)
      loop
        select id into v_ciclo_id from public.hh_modulo_ciclos
          where modulo_asignado_id = v_miembro.modulo_asignado_id and periodo = to_char(v_fecha,'YYYY-MM');
        if v_ciclo_id is null then continue; end if;

        v_nota := 'Backfill — simetría de dupla: su pareja ya tenía este día certificado';

        insert into public.hh_certificaciones
          (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, nota, hora_in, hora_out, created_at)
        values
          (replace(gen_random_uuid()::text,'-',''), v_org_id, v_miembro.modulo_asignado_id, v_ciclo_id, v_fecha, 1, v_nota,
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

        if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
          update public.hh_modulo_ciclos set estado = 'completado', updated_at = now()
            where id = v_ciclo_id and estado = 'en_progreso';
        end if;
      end loop;
    end loop;
  end loop;
end $$;

-- Verificación: todos los integrantes de cada dupla deberían quedar
-- con la misma cantidad de días certificados este mes.
select s.titulo as servicio, ma.codigo_externo as dupla, p.nombre, p.apellido,
  (select count(*) from public.hh_certificaciones c where c.modulo_asignado_id = ma.id) as dias_certificados
from public.hh_modulos_asignados ma
join public.hh_servicios s on s.id = ma.servicio_id
join public.hh_prestadores p on p.id = ma.prestador_id
where s.titulo ilike '%umbral%' and coalesce(ma.codigo_externo,'') <> '' and ma.estado = 'en_progreso'
order by s.titulo, ma.codigo_externo, p.apellido;
