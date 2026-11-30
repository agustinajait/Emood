begin;

-- Alta de Luz Alvarez (nueva, Turno 3, dupla H)
insert into public.hh_prestadores (id, nombre, apellido, activo, created_at)
values ('94861974ac104445afedb71eddbb72f0', 'Luz', 'Alvarez', true, now());
insert into public.hh_postulaciones (id, organization_id, servicio_id, prestador_id, estado, numero_dupla, created_at, updated_at)
values ('6833df2737d7475381f43347af53fed1', 'a9995322-b033-4469-8f05-c7c057a539ce', '89beabca9cd14ac2a5982390874fba8c', '94861974ac104445afedb71eddbb72f0', 'aceptada', 'H', now(), now());
insert into public.hh_modulos_asignados (id, organization_id, servicio_id, postulacion_id, prestador_id, protocolo, estado, codigo_externo, created_at, updated_at)
values ('2af35857feca4047a5f0b516f2d563b7', 'a9995322-b033-4469-8f05-c7c057a539ce', '89beabca9cd14ac2a5982390874fba8c', '6833df2737d7475381f43347af53fed1', '94861974ac104445afedb71eddbb72f0', '[{"item":"Jornada de operador territorial Umbral 0","descripcion":"Relevamiento diario en polígono asignado, alta de casos en plataforma de GCBA (KOBO) y carga de informes sociales según protocolo en plataforma Umbral 0.","tipo":"jornada"}]', 'en_progreso', 'H', now(), now());

-- Mayra Quito hace 2 turnos: se le agrega el modulo de Turno 3, dupla H
insert into public.hh_postulaciones (id, organization_id, servicio_id, prestador_id, estado, numero_dupla, created_at, updated_at)
values ('89f7f2e2422c40e69ea8b4eab867e296', 'a9995322-b033-4469-8f05-c7c057a539ce', '89beabca9cd14ac2a5982390874fba8c', (select prestador_id from public.hh_modulos_asignados where id = 'pk3fb551ybn8'), 'aceptada', 'H', now(), now());
insert into public.hh_modulos_asignados (id, organization_id, servicio_id, postulacion_id, prestador_id, protocolo, estado, codigo_externo, created_at, updated_at)
values ('1f7985911b4044d4a75a28c1f24592d2', 'a9995322-b033-4469-8f05-c7c057a539ce', '89beabca9cd14ac2a5982390874fba8c', '89f7f2e2422c40e69ea8b4eab867e296', (select prestador_id from public.hh_modulos_asignados where id = 'pk3fb551ybn8'), '[{"item":"Jornada de operador territorial Umbral 0","descripcion":"Relevamiento diario en polígono asignado, alta de casos en plataforma de GCBA (KOBO) y carga de informes sociales según protocolo en plataforma Umbral 0.","tipo":"jornada"}]', 'en_progreso', 'H', now(), now());

-- Limpieza total de noviembre en Umbral 0 (certificaciones e items quedaron
-- contaminados por varias correcciones previas basadas en supuestos incorrectos)
delete from public.hh_certificaciones cert
using public.hh_modulos_asignados ma, public.hh_servicios s
where cert.modulo_asignado_id = ma.id and ma.servicio_id = s.id
  and s.titulo ilike '%umbral%' and cert.fecha between '2026-11-01' and '2026-11-30';
update public.hh_modulo_items mi
set estado = 'pendiente', hora_inicio = null, hora_cierre = null, evidencia_nota = null, updated_at = now()
from public.hh_modulo_ciclos mc, public.hh_modulos_asignados ma, public.hh_servicios s
where mi.ciclo_id = mc.id and mc.modulo_asignado_id = ma.id and ma.servicio_id = s.id
  and s.titulo ilike '%umbral%' and mc.periodo = '2026-11';
update public.hh_modulo_ciclos mc
set estado = 'en_progreso', updated_at = now()
from public.hh_modulos_asignados ma, public.hh_servicios s
where mc.modulo_asignado_id = ma.id and ma.servicio_id = s.id
  and s.titulo ilike '%umbral%' and mc.periodo = '2026-11' and mc.estado <> 'en_progreso';

-- Crear el ciclo de noviembre + sus 20 items de jornada pendientes para
-- los 2 modulos nuevos (Luz, y el segundo de Mayra) -- para los que ya
-- existian, el ciclo de noviembre ya esta creado de antes.
do $$
declare
  v_ciclo_id text;
  v_i int;
begin
  if not exists (select 1 from public.hh_modulo_ciclos where modulo_asignado_id = '2af35857feca4047a5f0b516f2d563b7' and periodo = '2026-11') then
    v_ciclo_id := replace(gen_random_uuid()::text,'-','');
    insert into public.hh_modulo_ciclos (id, organization_id, modulo_asignado_id, periodo, estado, created_at, updated_at)
    values (v_ciclo_id, 'a9995322-b033-4469-8f05-c7c057a539ce', '2af35857feca4047a5f0b516f2d563b7', '2026-11', 'en_progreso', now(), now());
    for v_i in 1..20 loop
      insert into public.hh_modulo_items (id, organization_id, modulo_asignado_id, ciclo_id, item, descripcion, tipo, estado, created_at, updated_at)
      values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2af35857feca4047a5f0b516f2d563b7', v_ciclo_id,
        'Jornada de operador territorial Umbral 0 — Jornada ' || v_i || ' de 20',
        'Relevamiento diario en polígono asignado, alta de casos en plataforma de GCBA (KOBO) y carga de informes sociales según protocolo en plataforma Umbral 0.',
        'jornada', 'pendiente', now(), now());
    end loop;
  end if;
  if not exists (select 1 from public.hh_modulo_ciclos where modulo_asignado_id = '1f7985911b4044d4a75a28c1f24592d2' and periodo = '2026-11') then
    v_ciclo_id := replace(gen_random_uuid()::text,'-','');
    insert into public.hh_modulo_ciclos (id, organization_id, modulo_asignado_id, periodo, estado, created_at, updated_at)
    values (v_ciclo_id, 'a9995322-b033-4469-8f05-c7c057a539ce', '1f7985911b4044d4a75a28c1f24592d2', '2026-11', 'en_progreso', now(), now());
    for v_i in 1..20 loop
      insert into public.hh_modulo_items (id, organization_id, modulo_asignado_id, ciclo_id, item, descripcion, tipo, estado, created_at, updated_at)
      values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '1f7985911b4044d4a75a28c1f24592d2', v_ciclo_id,
        'Jornada de operador territorial Umbral 0 — Jornada ' || v_i || ' de 20',
        'Relevamiento diario en polígono asignado, alta de casos en plataforma de GCBA (KOBO) y carga de informes sociales según protocolo en plataforma Umbral 0.',
        'jornada', 'pendiente', now(), now());
    end loop;
  end if;
end $$;

-- Recarga de certificaciones reales de noviembre (desde la planilla de Releva)
do $$
declare
  v_ciclo_id text;
  v_item_id text;
  v_pendientes int;
begin
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0648ce9137b240cea2b7f82a29901787', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '10.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '17.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '17.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '0hcfbzd07y8g', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '1f7985911b4044d4a75a28c1f24592d2' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '1f7985911b4044d4a75a28c1f24592d2', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '1f7985911b4044d4a75a28c1f24592d2' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '1f7985911b4044d4a75a28c1f24592d2', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2af35857feca4047a5f0b516f2d563b7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2af35857feca4047a5f0b516f2d563b7', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2af35857feca4047a5f0b516f2d563b7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2af35857feca4047a5f0b516f2d563b7', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2fkw61chgrg5' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2fkw61chgrg5', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2fkw61chgrg5' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2fkw61chgrg5', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2fkw61chgrg5' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2fkw61chgrg5', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2fkw61chgrg5' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2fkw61chgrg5', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2fkw61chgrg5' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2fkw61chgrg5', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '2yfsgq2n98s7', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '3jxl24uyxv0p', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '410ba5c54c71446fb7ca629c0b3b1416', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '10.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '4h53diljhvcd', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '50fe2d9ff06a42c8bc510c6842122281', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '5f275f9339fc4456b97d54860ab6b86a' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '5f275f9339fc4456b97d54860ab6b86a', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '5f275f9339fc4456b97d54860ab6b86a' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '5f275f9339fc4456b97d54860ab6b86a', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '5f275f9339fc4456b97d54860ab6b86a' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '5f275f9339fc4456b97d54860ab6b86a', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '5f275f9339fc4456b97d54860ab6b86a' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '5f275f9339fc4456b97d54860ab6b86a', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '18.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '60d0d8eb9b6f4ad1887fd3548332c148', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '7bda794c441246bab395b8cdd076e8db', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', '8amhasrro8yd', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '11.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '11.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '10.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'bsyiu0olvfgg', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c20cb6da39b44fe7903851f1109c8446', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '19.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'd1a3363c2d814026a8b0a59f03dd8f9c', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '11.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '11.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '10.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f36a096f695b45ba965a514afdd45d81', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'f719b1863ee741ba949bb383a9bdb254', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '10.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '17.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '17.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '19.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'ghpvhnjqo7ty', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'k972dyoox59c', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-20', 1, 1, 'Carga real desde planilla Releva', '2026-11-20'::timestamptz + interval '9 hours', '2026-11-20'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'nxisbfdw5nwe', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'oa67wxduvrpv', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'pk3fb551ybn8', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-13', 1, 1, 'Carga real desde planilla Releva', '2026-11-13'::timestamptz + interval '9 hours', '2026-11-13'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-16', 1, 1, 'Carga real desde planilla Releva', '2026-11-16'::timestamptz + interval '9 hours', '2026-11-16'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-17', 1, 1, 'Carga real desde planilla Releva', '2026-11-17'::timestamptz + interval '9 hours', '2026-11-17'::timestamptz + interval '18.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-18', 1, 1, 'Carga real desde planilla Releva', '2026-11-18'::timestamptz + interval '9 hours', '2026-11-18'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-19', 1, 1, 'Carga real desde planilla Releva', '2026-11-19'::timestamptz + interval '9 hours', '2026-11-19'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-24', 1, 1, 'Carga real desde planilla Releva', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-25', 1, 1, 'Carga real desde planilla Releva', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-26', 1, 1, 'Carga real desde planilla Releva', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-27', 1, 1, 'Carga real desde planilla Releva', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'psy5y00n8pcm', v_ciclo_id, '2026-11-30', 1, 1, 'Carga real desde planilla Releva', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-02', 1, 1, 'Carga real desde planilla Releva', '2026-11-02'::timestamptz + interval '9 hours', '2026-11-02'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-03', 1, 1, 'Carga real desde planilla Releva', '2026-11-03'::timestamptz + interval '9 hours', '2026-11-03'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-04', 1, 1, 'Carga real desde planilla Releva', '2026-11-04'::timestamptz + interval '9 hours', '2026-11-04'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-05', 1, 1, 'Carga real desde planilla Releva', '2026-11-05'::timestamptz + interval '9 hours', '2026-11-05'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-06', 1, 1, 'Carga real desde planilla Releva', '2026-11-06'::timestamptz + interval '9 hours', '2026-11-06'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-11', 1, 1, 'Carga real desde planilla Releva', '2026-11-11'::timestamptz + interval '9 hours', '2026-11-11'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'xnmn2y6izglb', v_ciclo_id, '2026-11-12', 1, 1, 'Carga real desde planilla Releva', '2026-11-12'::timestamptz + interval '9 hours', '2026-11-12'::timestamptz + interval '13.0 hours', now());
  end if;

  -- sustituciones cruzadas de Marina/Mia/Rocio en turnos donde no tienen modulo propio
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-30', 1, 2, 'Sustitucion cruzada confirmada por el usuario', '2026-11-30'::timestamptz + interval '9 hours', '2026-11-30'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-26', 1, 2, 'Sustitucion cruzada confirmada por el usuario', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'fkiy34z7yplp', v_ciclo_id, '2026-11-26', 1, 3, 'Sustitucion cruzada confirmada por el usuario', '2026-11-26'::timestamptz + interval '9 hours', '2026-11-26'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-25', 1, 2, 'Sustitucion cruzada confirmada por el usuario', '2026-11-25'::timestamptz + interval '9 hours', '2026-11-25'::timestamptz + interval '16.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'n5t77jm64x53', v_ciclo_id, '2026-11-24', 1, 2, 'Sustitucion cruzada confirmada por el usuario', '2026-11-24'::timestamptz + interval '9 hours', '2026-11-24'::timestamptz + interval '13.0 hours', now());
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    insert into public.hh_certificaciones (id, organization_id, modulo_asignado_id, ciclo_id, fecha, modulo_idx, turno, nota, hora_in, hora_out, created_at)
    values (replace(gen_random_uuid()::text,'-',''), 'a9995322-b033-4469-8f05-c7c057a539ce', 'c15cde0af5f140a1bcb4380501dfd726', v_ciclo_id, '2026-11-27', 1, 2, 'Sustitucion cruzada confirmada por el usuario', '2026-11-27'::timestamptz + interval '9 hours', '2026-11-27'::timestamptz + interval '13.0 hours', now());
  end if;

  -- marcar aprobados tantos items de jornada como dias reales certificados por modulo
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0648ce9137b240cea2b7f82a29901787' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 18
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '0hcfbzd07y8g' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 18
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '1f7985911b4044d4a75a28c1f24592d2' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 2
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2af35857feca4047a5f0b516f2d563b7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 2
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2fkw61chgrg5' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 5
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '2yfsgq2n98s7' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '3jxl24uyxv0p' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '410ba5c54c71446fb7ca629c0b3b1416' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '4h53diljhvcd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 12
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '50fe2d9ff06a42c8bc510c6842122281' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 10
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '5f275f9339fc4456b97d54860ab6b86a' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 4
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '60d0d8eb9b6f4ad1887fd3548332c148' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 16
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '7bda794c441246bab395b8cdd076e8db' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = '8amhasrro8yd' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'bsyiu0olvfgg' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 15
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c15cde0af5f140a1bcb4380501dfd726' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 19
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'c20cb6da39b44fe7903851f1109c8446' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'd1a3363c2d814026a8b0a59f03dd8f9c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 16
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f36a096f695b45ba965a514afdd45d81' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 18
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'f719b1863ee741ba949bb383a9bdb254' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'fkiy34z7yplp' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 21
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'ghpvhnjqo7ty' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 16
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'k972dyoox59c' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'n5t77jm64x53' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 20
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'nxisbfdw5nwe' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 15
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'oa67wxduvrpv' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'pk3fb551ybn8' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 15
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'psy5y00n8pcm' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 17
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
  select id into v_ciclo_id from public.hh_modulo_ciclos where modulo_asignado_id = 'xnmn2y6izglb' and periodo = '2026-11';
  if v_ciclo_id is not null then
    for v_item_id in
      select id from public.hh_modulo_items where ciclo_id = v_ciclo_id and tipo = 'jornada' order by created_at asc limit 7
    loop
      update public.hh_modulo_items set estado = 'aprobado', updated_at = now() where id = v_item_id;
    end loop;
    if not exists (select 1 from public.hh_modulo_items where ciclo_id = v_ciclo_id and estado <> 'aprobado') then
      update public.hh_modulo_ciclos set estado = 'completado', updated_at = now() where id = v_ciclo_id;
    end if;
  end if;
end $$;

commit;

-- Verificacion final: dias y horas certificadas por persona/modulo
select p.nombre, p.apellido, s.titulo as servicio, ma.codigo_externo as dupla,
  count(c.id) as dias, round(sum(extract(epoch from (c.hora_out - c.hora_in))/3600)::numeric,1) as horas
from public.hh_modulos_asignados ma
join public.hh_servicios s on s.id = ma.servicio_id
join public.hh_prestadores p on p.id = ma.prestador_id
left join public.hh_certificaciones c on c.modulo_asignado_id = ma.id
where s.titulo ilike '%umbral%'
group by p.nombre, p.apellido, s.titulo, ma.codigo_externo
order by p.apellido, s.titulo;