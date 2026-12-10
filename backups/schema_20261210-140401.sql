--
-- PostgreSQL database dump
--

\restrict hWk5b2ieKi0BLDEo20kD56gDWPWGSm0dG94OuaWidbjBpXaPKu9MFzgSG7xeFhI

-- Dumped from database version 17.6
-- Dumped by pg_dump version 17.12 (Ubuntu 17.12-1.pgdg26.04+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA auth;


--
-- Name: extensions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA extensions;


--
-- Name: graphql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql;


--
-- Name: graphql_public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql_public;


--
-- Name: pgbouncer; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA pgbouncer;


--
-- Name: realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA realtime;


--
-- Name: storage; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA storage;


--
-- Name: vault; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA vault;


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;


--
-- Name: EXTENSION pg_stat_statements; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_stat_statements IS 'track planning and execution statistics of all SQL statements executed';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: supabase_vault; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;


--
-- Name: EXTENSION supabase_vault; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION supabase_vault IS 'Supabase Vault Extension';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: aal_level; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.aal_level AS ENUM (
    'aal1',
    'aal2',
    'aal3'
);


--
-- Name: code_challenge_method; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.code_challenge_method AS ENUM (
    's256',
    'plain'
);


--
-- Name: factor_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_status AS ENUM (
    'unverified',
    'verified'
);


--
-- Name: factor_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_type AS ENUM (
    'totp',
    'webauthn',
    'phone',
    'recovery_code'
);


--
-- Name: oauth_authorization_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_authorization_status AS ENUM (
    'pending',
    'approved',
    'denied',
    'expired'
);


--
-- Name: oauth_client_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_client_type AS ENUM (
    'public',
    'confidential'
);


--
-- Name: oauth_registration_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_registration_type AS ENUM (
    'dynamic',
    'manual'
);


--
-- Name: oauth_response_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_response_type AS ENUM (
    'code'
);


--
-- Name: one_time_token_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.one_time_token_type AS ENUM (
    'confirmation_token',
    'reauthentication_token',
    'recovery_token',
    'email_change_token_new',
    'email_change_token_current',
    'phone_change_token'
);


--
-- Name: action; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'TRUNCATE',
    'ERROR'
);


--
-- Name: equality_op; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.equality_op AS ENUM (
    'eq',
    'neq',
    'lt',
    'lte',
    'gt',
    'gte',
    'in',
    'like',
    'ilike',
    'is',
    'match',
    'imatch',
    'isdistinct'
);


--
-- Name: user_defined_filter; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.user_defined_filter AS (
	column_name text,
	op realtime.equality_op,
	value text,
	negate boolean
);


--
-- Name: wal_column; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_column AS (
	name text,
	type_name text,
	type_oid oid,
	value jsonb,
	is_pkey boolean,
	is_selectable boolean
);


--
-- Name: wal_rls; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_rls AS (
	wal jsonb,
	is_rls_enabled boolean,
	subscription_ids uuid[],
	errors text[]
);


--
-- Name: buckettype; Type: TYPE; Schema: storage; Owner: -
--

CREATE TYPE storage.buckettype AS ENUM (
    'STANDARD',
    'ANALYTICS',
    'VECTOR'
);


--
-- Name: email(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$$;


--
-- Name: FUNCTION email(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.email() IS 'Deprecated. Use auth.jwt() -> ''email'' instead.';


--
-- Name: jwt(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
  select 
    coalesce(
        nullif(current_setting('request.jwt.claim', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')
    )::jsonb
$$;


--
-- Name: role(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$$;


--
-- Name: FUNCTION role(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.role() IS 'Deprecated. Use auth.jwt() -> ''role'' instead.';


--
-- Name: uid(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;


--
-- Name: FUNCTION uid(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.uid() IS 'Deprecated. Use auth.jwt() -> ''sub'' instead.';


--
-- Name: grant_pg_cron_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_cron_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_cron'
  )
  THEN
    grant usage on schema cron to postgres with grant option;

    alter default privileges in schema cron grant all on tables to postgres with grant option;
    alter default privileges in schema cron grant all on functions to postgres with grant option;
    alter default privileges in schema cron grant all on sequences to postgres with grant option;

    alter default privileges for user supabase_admin in schema cron grant all
        on sequences to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on tables to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on functions to postgres with grant option;

    grant all privileges on all tables in schema cron to postgres with grant option;
    revoke all on table cron.job from postgres;
    grant select on table cron.job to postgres with grant option;
    revoke trigger on cron.job_run_details from postgres;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_cron_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_cron_access() IS 'Grants access to pg_cron';


--
-- Name: grant_pg_graphql_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_graphql_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
begin
    if not exists (
        select 1
        from pg_catalog.pg_event_trigger_ddl_commands() ev
        join pg_catalog.pg_extension e on ev.objid = e.oid
        where e.extname = 'pg_graphql'
    ) then
        return;
    end if;

    drop function if exists graphql_public.graphql;
    create or replace function graphql_public.graphql(
        "operationName" text default null,
        query text default null,
        variables jsonb default null,
        extensions jsonb default null
    )
        returns jsonb
        language sql
    as $$
        select graphql.resolve(
            query := query,
            variables := coalesce(variables, '{}'),
            "operationName" := "operationName",
            extensions := extensions
        );
    $$;

    -- Attach the wrapper to the extension so DROP EXTENSION cascades to it,
    -- which in turn triggers set_graphql_placeholder to reinstall the "not enabled" stub.
    alter extension pg_graphql add function graphql_public.graphql(text, text, jsonb, jsonb);

    grant usage on schema graphql to postgres, anon, authenticated, service_role;
    grant execute on function graphql.resolve to postgres, anon, authenticated, service_role;
    grant usage on schema graphql to postgres with grant option;
    grant usage on schema graphql_public to postgres with grant option;
end;
$_$;


--
-- Name: FUNCTION grant_pg_graphql_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_graphql_access() IS 'Grants access to pg_graphql';


--
-- Name: grant_pg_net_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_net_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_net'
  )
  THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_roles
      WHERE rolname = 'supabase_functions_admin'
    )
    THEN
      CREATE USER supabase_functions_admin NOINHERIT CREATEROLE LOGIN NOREPLICATION;
    END IF;

    GRANT USAGE ON SCHEMA net TO supabase_functions_admin, postgres, anon, authenticated, service_role;

    IF EXISTS (
      SELECT FROM pg_extension
      WHERE extname = 'pg_net'
      -- all versions in use on existing projects as of 2025-02-20
      -- version 0.12.0 onwards don't need these applied
      AND extversion IN ('0.2', '0.6', '0.7', '0.7.1', '0.8.0', '0.10.0', '0.11.0')
    ) THEN
      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;

      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;

      REVOKE ALL ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;
      REVOKE ALL ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;

      GRANT EXECUTE ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
      GRANT EXECUTE ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
    END IF;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_net_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_net_access() IS 'Grants access to pg_net';


--
-- Name: pgrst_ddl_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_ddl_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  cmd record;
  obj_schema text;
BEGIN
  FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
  LOOP
    -- triggers and rules have no schema of their own (schema_name is NULL),
    -- so use the schema of the table they belong to
    obj_schema := CASE
      WHEN cmd.object_type IN ('trigger', 'rule')
        THEN (pg_identify_object_as_address(cmd.classid, cmd.objid, cmd.objsubid)).object_names[1]
      ELSE cmd.schema_name
    END;

    IF cmd.command_tag IN (
      'CREATE SCHEMA', 'ALTER SCHEMA'
    , 'CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO', 'ALTER TABLE'
    , 'CREATE FOREIGN TABLE', 'ALTER FOREIGN TABLE'
    , 'CREATE VIEW', 'ALTER VIEW'
    , 'CREATE MATERIALIZED VIEW', 'ALTER MATERIALIZED VIEW'
    , 'CREATE FUNCTION', 'ALTER FUNCTION'
    , 'CREATE TRIGGER'
    , 'CREATE TYPE', 'ALTER TYPE'
    , 'CREATE RULE'
    , 'COMMENT'
    )
    -- don't notify in case of CREATE TEMP table or other objects created on pg_temp
    -- also exclude any objects inside Supabase schemas
    AND COALESCE(obj_schema, '') NOT IN ('pg_temp', 'auth', 'realtime', '_realtime', 'storage')
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: pgrst_drop_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_drop_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  obj record;
  obj_schema text;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_dropped_objects()
  LOOP
    -- triggers and rules have no schema of their own (schema_name is NULL),
    -- so use the schema of the table they belonged to
    obj_schema := CASE
      WHEN obj.object_type IN ('trigger', 'rule') THEN obj.address_names[1]
      ELSE obj.schema_name
    END;

    IF obj.object_type IN (
      'schema'
    , 'table'
    , 'foreign table'
    , 'view'
    , 'materialized view'
    , 'function'
    , 'trigger'
    , 'type'
    , 'rule'
    )
    AND obj.is_temporary IS false -- no pg_temp objects
    -- also exclude any objects inside Supabase schemas
    AND COALESCE(obj_schema, '') NOT IN ('pg_temp', 'auth', 'realtime', '_realtime', 'storage')
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: set_graphql_placeholder(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
    DECLARE
    graphql_is_dropped bool;
    BEGIN
    graphql_is_dropped = (
        SELECT ev.schema_name = 'graphql_public'
        FROM pg_event_trigger_dropped_objects() AS ev
        WHERE ev.schema_name = 'graphql_public'
    );

    IF graphql_is_dropped
    THEN
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language plpgsql
            set search_path to ''
        as $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;
    END IF;

    END;
$_$;


--
-- Name: FUNCTION set_graphql_placeholder(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.set_graphql_placeholder() IS 'Reintroduces placeholder function for graphql_public.graphql';


--
-- Name: graphql(text, text, jsonb, jsonb); Type: FUNCTION; Schema: graphql_public; Owner: -
--

CREATE FUNCTION graphql_public.graphql("operationName" text DEFAULT NULL::text, query text DEFAULT NULL::text, variables jsonb DEFAULT NULL::jsonb, extensions jsonb DEFAULT NULL::jsonb) RETURNS jsonb
    LANGUAGE plpgsql
    AS $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;


--
-- Name: get_auth(text); Type: FUNCTION; Schema: pgbouncer; Owner: -
--

CREATE FUNCTION pgbouncer.get_auth(p_usename text) RETURNS TABLE(username text, password text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $_$
  BEGIN
      RAISE DEBUG 'PgBouncer auth request: %', p_usename;

      RETURN QUERY
      SELECT
          rolname::text,
          CASE WHEN rolvaliduntil < now()
              THEN null
              ELSE rolpassword::text
          END
      FROM pg_authid
      WHERE rolname=$1 and rolcanlogin;
  END;
  $_$;


--
-- Name: decrementar_estoque(text, double precision); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.decrementar_estoque(p_codigo text, p_quantidade double precision) RETURNS double precision
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_estoque DOUBLE PRECISION;
BEGIN
    SELECT estoque INTO v_estoque FROM materiais WHERE codigo = p_codigo;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Material % não encontrado.', p_codigo;
    END IF;

    IF v_estoque < p_quantidade THEN
        RAISE EXCEPTION 'Estoque insuficiente. Disponível: %, Solicitado: %', v_estoque, p_quantidade;
    END IF;

    UPDATE materiais SET
        estoque = estoque - p_quantidade,
        indicador = CASE WHEN estoque_minimo > 0
            THEN ROUND(((estoque - p_quantidade) / estoque_minimo)::numeric, 2)::double precision
            ELSE 0 END
    WHERE codigo = p_codigo;

    RETURN v_estoque - p_quantidade;
END;
$$;


--
-- Name: decrementar_estoque_cd(text, text, numeric); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.decrementar_estoque_cd(p_cod_material text, p_cod_cd text, p_quantidade numeric) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_estoque_atual NUMERIC := 0;
BEGIN
    SELECT COALESCE(estoque, 0) INTO v_estoque_atual
    FROM estoque_cd
    WHERE cod_material = p_cod_material AND cod_cd = p_cod_cd
    FOR UPDATE;
    v_estoque_atual := COALESCE(v_estoque_atual, 0);  -- sem linha no CD = saldo 0

    IF v_estoque_atual < p_quantidade THEN
        RAISE EXCEPTION 'Estoque insuficiente no CD %. Disponível: %, Solicitado: %',
            p_cod_cd, v_estoque_atual, p_quantidade;
    END IF;

    INSERT INTO estoque_cd (cod_material, cod_cd, estoque)
    VALUES (p_cod_material, p_cod_cd, v_estoque_atual - p_quantidade)
    ON CONFLICT (cod_material, cod_cd)
    DO UPDATE SET estoque = v_estoque_atual - p_quantidade;
END;
$$;


--
-- Name: estornar_item_entrada(integer, text, numeric, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.estornar_item_entrada(p_entrada_id integer, p_cod_material text, p_quantidade numeric, p_cod_cd text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_estoque_global NUMERIC;
    v_estoque_minimo NUMERIC;
    v_estoque_cd NUMERIC := 0;
BEGIN
    SELECT estoque, estoque_minimo INTO v_estoque_global, v_estoque_minimo
    FROM materiais WHERE codigo = p_cod_material FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Material % não encontrado.', p_cod_material;
    END IF;

    IF COALESCE(v_estoque_global, 0) < p_quantidade THEN
        RAISE EXCEPTION 'Estoque global insuficiente para estornar. Disponível: %, Solicitado: %',
            COALESCE(v_estoque_global, 0), p_quantidade;
    END IF;

    SELECT COALESCE(estoque, 0) INTO v_estoque_cd
    FROM estoque_cd
    WHERE cod_material = p_cod_material AND cod_cd = p_cod_cd
    FOR UPDATE;
    v_estoque_cd := COALESCE(v_estoque_cd, 0);  -- sem linha no CD = saldo 0

    IF v_estoque_cd < p_quantidade THEN
        RAISE EXCEPTION 'Estoque insuficiente no CD % para estornar. Disponível: %, Solicitado: %',
            p_cod_cd, v_estoque_cd, p_quantidade;
    END IF;

    UPDATE materiais SET
        estoque = estoque - p_quantidade,
        indicador = CASE WHEN estoque_minimo > 0
            THEN ROUND(((estoque - p_quantidade) / estoque_minimo)::numeric, 2)::double precision
            ELSE 0 END
    WHERE codigo = p_cod_material;

    UPDATE estoque_cd SET estoque = estoque - p_quantidade
    WHERE cod_material = p_cod_material AND cod_cd = p_cod_cd;

    INSERT INTO log_estornos_entrada (entrada_id, dados_item)
    SELECT id, to_jsonb(e.*) FROM entradas e WHERE e.id = p_entrada_id;

    DELETE FROM entradas WHERE id = p_entrada_id;
END;
$$;


--
-- Name: excluir_e_reordenar_item_solicitacao(text, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.excluir_e_reordenar_item_solicitacao(p_numero text, p_item integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    r RECORD;
    v_indice INTEGER := 1;
BEGIN
    DELETE FROM solicitacoes_compra WHERE numero = p_numero AND item = p_item;

    FOR r IN SELECT item FROM solicitacoes_compra WHERE numero = p_numero ORDER BY item
    LOOP
        IF r.item <> v_indice THEN
            UPDATE solicitacoes_compra SET item = v_indice
            WHERE numero = p_numero AND item = r.item;
        END IF;
        v_indice := v_indice + 1;
    END LOOP;
END;
$$;


--
-- Name: ferr_corrigir_termo(bigint, uuid, text, text, date, boolean, text, text, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_corrigir_termo(p_numero bigint, p_chave uuid, p_tipo text, p_matricula text, p_data_prevista date, p_carga_inicial boolean, p_observacao text, p_usuario text, p_itens jsonb) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
    t          termos_ferramenta%ROWTYPE;
    c          colaboradores%ROWTYPE;
    f          ferramentas%ROWTYPE;
    pt         patrimonios_ferramenta%ROWTYPE;
    p          posse_ferramenta%ROWTYPE;
    v_filial   TEXT;
    it         JSONB;
    v_cod      TEXT;
    v_qtd      NUMERIC;
    v_pat      TEXT;
    v_cond     TEXT;
    v_custo    NUMERIC;
    v_saldo    NUMERIC;
    v_pats_carga TEXT[] := ARRAY[]::TEXT[];
    v_carga    BOOLEAN := coalesce(p_carga_inicial, FALSE);
BEGIN
    IF p_chave IS NULL THEN RAISE EXCEPTION 'Chave de idempotência ausente.'; END IF;
    PERFORM pg_advisory_xact_lock(hashtext('ferr_corrigir:' || p_chave::TEXT));

    SELECT * INTO t FROM termos_ferramenta WHERE numero = p_numero FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Termo % não encontrado.', p_numero; END IF;
    -- Já corrigido com esta chave (clique duplo ou repetição após queda de rede).
    IF t.chave_correcao IS NOT DISTINCT FROM p_chave THEN RETURN t.numero; END IF;
    IF t.tipo NOT IN ('ENTREGA', 'EMPRESTIMO') THEN
        RAISE EXCEPTION 'O termo % é de %: só termo de entrega ou empréstimo pode ser corrigido.', p_numero, t.tipo;
    END IF;
    IF t.status <> 'EMITIDO' THEN
        RAISE EXCEPTION 'O termo % está % e não pode ser corrigido: só termo aguardando assinatura.',
            p_numero, t.status;
    END IF;

    IF coalesce(trim(p_usuario), '') = '' THEN RAISE EXCEPTION 'Usuário não informado.'; END IF;
    IF p_tipo NOT IN ('ENTREGA', 'EMPRESTIMO') THEN
        RAISE EXCEPTION 'Tipo de termo inválido: %', p_tipo;
    END IF;
    IF p_itens IS NULL OR jsonb_typeof(p_itens) <> 'array' OR jsonb_array_length(p_itens) = 0 THEN
        RAISE EXCEPTION 'Inclua ao menos uma ferramenta no termo.';
    END IF;
    IF p_tipo = 'EMPRESTIMO' THEN
        IF p_data_prevista IS NULL OR p_data_prevista < (now() AT TIME ZONE 'America/Sao_Paulo')::date THEN
            RAISE EXCEPTION 'Empréstimo exige data prevista de devolução a partir de hoje.';
        END IF;
        IF v_carga THEN RAISE EXCEPTION 'Carga inicial só vale para entrega permanente.'; END IF;
    END IF;
    IF EXISTS (SELECT 1 FROM posse_ferramenta
                WHERE termo_origem = p_numero AND (situacao <> 'EM_POSSE' OR qtd_devolvida > 0)) THEN
        RAISE EXCEPTION 'O termo % já teve devolução ou ocorrência e não pode ser corrigido.', p_numero;
    END IF;

    SELECT * INTO c FROM colaboradores WHERE matricula = p_matricula;
    IF NOT FOUND THEN RAISE EXCEPTION 'Colaborador % não encontrado.', p_matricula; END IF;
    IF NOT c.ativo THEN RAISE EXCEPTION 'O colaborador % (%) está desligado.', c.nome, c.matricula; END IF;
    SELECT nome INTO v_filial FROM filiais WHERE codigo::TEXT = c.cod_filial::TEXT LIMIT 1;

    -- Trava as ferramentas antigas e novas sempre na mesma ordem (evita deadlock).
    PERFORM 1 FROM ferramentas
     WHERE codigo IN (SELECT cod_ferramenta FROM posse_ferramenta WHERE termo_origem = p_numero
                      UNION
                      SELECT upper(trim(e->>'cod_ferramenta')) FROM jsonb_array_elements(p_itens) e)
     ORDER BY codigo FOR UPDATE;

    -- 1. Estorno dos itens antigos.
    FOR p IN SELECT * FROM posse_ferramenta WHERE termo_origem = p_numero ORDER BY id LOOP
        SELECT coalesce(estoque, 0) INTO v_saldo FROM ferramentas WHERE codigo = p.cod_ferramenta;
        IF t.carga_inicial THEN
            -- A carga inicial lançou entrada e saída juntas: desfaz as duas (saldo não muda).
            INSERT INTO movimentos_ferramentaria
                (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, patrimonio, termo_numero, observacao, usuario)
            VALUES ('ESTORNO', p.cod_ferramenta, p.quantidade, p.custo_unitario, v_saldo + p.quantidade,
                    p.patrimonio, p_numero, 'Correção do termo: estorno da saída (carga inicial)', p_usuario),
                   ('ESTORNO', p.cod_ferramenta, -p.quantidade, p.custo_unitario, v_saldo,
                    p.patrimonio, p_numero, 'Correção do termo: estorno da entrada (carga inicial)', p_usuario);
            IF p.patrimonio IS NOT NULL THEN
                v_pats_carga := array_append(v_pats_carga, p.patrimonio);
            END IF;
        ELSE
            UPDATE ferramentas SET estoque = v_saldo + p.quantidade WHERE codigo = p.cod_ferramenta;
            INSERT INTO movimentos_ferramentaria
                (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, patrimonio, termo_numero, observacao, usuario)
            VALUES ('ESTORNO', p.cod_ferramenta, p.quantidade, p.custo_unitario, v_saldo + p.quantidade,
                    p.patrimonio, p_numero, 'Correção do termo: volta para a ferramentaria', p_usuario);
            IF p.patrimonio IS NOT NULL THEN
                UPDATE patrimonios_ferramenta SET situacao = 'FERRAMENTARIA' WHERE numero = p.patrimonio;
            END IF;
        END IF;
    END LOOP;
    DELETE FROM posse_ferramenta WHERE termo_origem = p_numero;
    -- Patrimônio criado pela carga inicial deste termo deixa de existir (pode ser lançado de novo).
    IF array_length(v_pats_carga, 1) > 0 THEN
        DELETE FROM patrimonios_ferramenta WHERE numero = ANY (v_pats_carga) AND situacao = 'EM_POSSE';
    END IF;

    -- 2. Cabeçalho com os dados corrigidos (dados do colaborador da época da correção).
    UPDATE termos_ferramenta
       SET tipo = p_tipo, matricula = c.matricula, nome_colaborador = c.nome, funcao = c.funcao,
           cod_filial = c.cod_filial, nome_filial = v_filial,
           data_prevista_devolucao = CASE WHEN p_tipo = 'EMPRESTIMO' THEN p_data_prevista END,
           carga_inicial = v_carga, observacao = nullif(trim(p_observacao), ''),
           chave_correcao = p_chave, correcoes = coalesce(correcoes, 0) + 1,
           corrigido_em = now(), corrigido_por = p_usuario
     WHERE numero = p_numero;

    -- 3. Itens novos: mesmas regras de ferr_emitir_termo.
    FOR it IN SELECT * FROM jsonb_array_elements(p_itens) LOOP
        v_cod  := upper(trim(it->>'cod_ferramenta'));
        v_qtd  := coalesce((it->>'quantidade')::NUMERIC, 0);
        v_pat  := nullif(upper(trim(coalesce(it->>'patrimonio', ''))), '');
        v_cond := coalesce(nullif(it->>'condicao', ''), 'NOVA');
        IF v_cond NOT IN ('NOVA', 'USADA_BOA') THEN RAISE EXCEPTION 'Condição inválida: %', v_cond; END IF;
        IF v_qtd <= 0 THEN RAISE EXCEPTION 'Quantidade inválida para %.', v_cod; END IF;

        SELECT * INTO f FROM ferramentas WHERE codigo = v_cod;
        IF NOT FOUND THEN RAISE EXCEPTION 'Ferramenta % não encontrada.', v_cod; END IF;
        IF NOT f.ativo THEN RAISE EXCEPTION 'A ferramenta % está inativa.', f.codigo; END IF;
        v_saldo := coalesce(f.estoque, 0);

        IF f.controla_patrimonio THEN
            IF v_pat IS NULL THEN RAISE EXCEPTION 'Informe o patrimônio da ferramenta %.', f.codigo; END IF;
            IF v_qtd <> 1 THEN RAISE EXCEPTION 'Ferramenta com patrimônio vai uma unidade por linha (%).', f.codigo; END IF;
            IF v_carga THEN
                v_custo := coalesce((it->>'custo_unitario')::NUMERIC, f.custo_reposicao);
                IF v_custo IS NOT NULL AND v_custo < 0 THEN RAISE EXCEPTION 'Custo negativo em %.', f.codigo; END IF;
                IF EXISTS (SELECT 1 FROM patrimonios_ferramenta WHERE numero = v_pat) THEN
                    RAISE EXCEPTION 'O patrimônio % já está cadastrado: use a entrega normal.', v_pat;
                END IF;
                INSERT INTO patrimonios_ferramenta (numero, cod_ferramenta, custo_aquisicao, situacao, criado_por)
                VALUES (v_pat, f.codigo, v_custo, 'EM_POSSE', p_usuario);
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, patrimonio, termo_numero, observacao, usuario)
                VALUES ('ENTRADA', f.codigo, 1, v_custo, v_saldo + 1, v_pat, p_numero, 'Carga inicial (já estava com o técnico)', p_usuario),
                       ('SAIDA_TERMO', f.codigo, -1, v_custo, v_saldo, v_pat, p_numero, NULL, p_usuario);
            ELSE
                SELECT * INTO pt FROM patrimonios_ferramenta WHERE numero = v_pat FOR UPDATE;
                IF NOT FOUND THEN RAISE EXCEPTION 'Patrimônio % não cadastrado.', v_pat; END IF;
                IF pt.cod_ferramenta <> f.codigo THEN
                    RAISE EXCEPTION 'O patrimônio % pertence à ferramenta %, não a %.', v_pat, pt.cod_ferramenta, f.codigo;
                END IF;
                IF pt.situacao <> 'FERRAMENTARIA' THEN
                    RAISE EXCEPTION 'O patrimônio % não está disponível na ferramentaria (situação %).', v_pat, pt.situacao;
                END IF;
                IF v_saldo < 1 THEN RAISE EXCEPTION 'Saldo da ferramentaria insuficiente para %.', f.codigo; END IF;
                v_custo := coalesce(pt.custo_aquisicao, f.custo_medio, f.custo_reposicao);
                UPDATE patrimonios_ferramenta SET situacao = 'EM_POSSE' WHERE numero = v_pat;
                UPDATE ferramentas SET estoque = v_saldo - 1 WHERE codigo = f.codigo;
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, patrimonio, termo_numero, usuario)
                VALUES ('SAIDA_TERMO', f.codigo, -1, v_custo, v_saldo - 1, v_pat, p_numero, p_usuario);
            END IF;
        ELSE
            IF v_pat IS NOT NULL THEN
                RAISE EXCEPTION 'A ferramenta % não é controlada por patrimônio.', f.codigo;
            END IF;
            IF v_carga THEN
                v_custo := coalesce((it->>'custo_unitario')::NUMERIC, f.custo_reposicao);
                IF v_custo IS NOT NULL AND v_custo < 0 THEN RAISE EXCEPTION 'Custo negativo em %.', f.codigo; END IF;
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, termo_numero, observacao, usuario)
                VALUES ('ENTRADA', f.codigo, v_qtd, v_custo, v_saldo + v_qtd, p_numero, 'Carga inicial (já estava com o técnico)', p_usuario),
                       ('SAIDA_TERMO', f.codigo, -v_qtd, v_custo, v_saldo, p_numero, NULL, p_usuario);
            ELSE
                IF v_qtd > v_saldo THEN
                    RAISE EXCEPTION 'Saldo da ferramentaria insuficiente para % (disponível %, pedido %).',
                        f.codigo, v_saldo, v_qtd;
                END IF;
                v_custo := coalesce(f.custo_medio, f.custo_reposicao);
                UPDATE ferramentas SET estoque = v_saldo - v_qtd WHERE codigo = f.codigo;
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, termo_numero, usuario)
                VALUES ('SAIDA_TERMO', f.codigo, -v_qtd, v_custo, v_saldo - v_qtd, p_numero, p_usuario);
            END IF;
        END IF;

        INSERT INTO posse_ferramenta
            (termo_origem, matricula, cod_ferramenta, descricao_ferramenta, patrimonio, quantidade,
             custo_unitario, condicao_entrega, modo, data_prevista_devolucao)
        VALUES (p_numero, c.matricula, f.codigo, f.descricao, v_pat, v_qtd,
                round(v_custo, 2), v_cond, p_tipo,
                CASE WHEN p_tipo = 'EMPRESTIMO' THEN p_data_prevista END);
    END LOOP;

    RETURN p_numero;
END;
$$;


--
-- Name: ferr_emitir_termo(uuid, text, text, date, boolean, text, text, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_emitir_termo(p_chave uuid, p_tipo text, p_matricula text, p_data_prevista date, p_carga_inicial boolean, p_observacao text, p_usuario text, p_itens jsonb) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
    c          colaboradores%ROWTYPE;
    f          ferramentas%ROWTYPE;
    pt         patrimonios_ferramenta%ROWTYPE;
    v_numero   BIGINT;
    v_filial   TEXT;
    it         JSONB;
    v_cod      TEXT;
    v_qtd      NUMERIC;
    v_pat      TEXT;
    v_cond     TEXT;
    v_custo    NUMERIC;
    v_saldo    NUMERIC;
    v_carga    BOOLEAN := coalesce(p_carga_inicial, FALSE);
BEGIN
    IF p_chave IS NULL THEN RAISE EXCEPTION 'Chave de idempotência ausente.'; END IF;
    -- Duas chamadas simultâneas com a mesma chave: a segunda espera a primeira terminar.
    PERFORM pg_advisory_xact_lock(hashtext('ferr_termo:' || p_chave::TEXT));
    SELECT numero INTO v_numero FROM termos_ferramenta WHERE chave_idempotencia = p_chave;
    IF FOUND THEN RETURN v_numero; END IF;

    IF coalesce(trim(p_usuario), '') = '' THEN RAISE EXCEPTION 'Usuário não informado.'; END IF;
    IF p_tipo NOT IN ('ENTREGA', 'EMPRESTIMO') THEN
        RAISE EXCEPTION 'Tipo de termo inválido para emissão: %', p_tipo;
    END IF;
    IF p_itens IS NULL OR jsonb_typeof(p_itens) <> 'array' OR jsonb_array_length(p_itens) = 0 THEN
        RAISE EXCEPTION 'Inclua ao menos uma ferramenta no termo.';
    END IF;
    IF p_tipo = 'EMPRESTIMO' THEN
        -- "hoje" no horário de Brasília (o servidor roda em UTC)
        IF p_data_prevista IS NULL OR p_data_prevista < (now() AT TIME ZONE 'America/Sao_Paulo')::date THEN
            RAISE EXCEPTION 'Empréstimo exige data prevista de devolução a partir de hoje.';
        END IF;
        IF v_carga THEN RAISE EXCEPTION 'Carga inicial só vale para entrega permanente.'; END IF;
    END IF;

    SELECT * INTO c FROM colaboradores WHERE matricula = p_matricula;
    IF NOT FOUND THEN RAISE EXCEPTION 'Colaborador de matrícula % não encontrado.', p_matricula; END IF;
    IF NOT c.ativo THEN RAISE EXCEPTION 'O colaborador % (%) está desligado.', c.nome, c.matricula; END IF;
    SELECT nome INTO v_filial FROM filiais WHERE codigo::TEXT = c.cod_filial::TEXT LIMIT 1;

    INSERT INTO termos_ferramenta
        (chave_idempotencia, tipo, matricula, nome_colaborador, funcao, cod_filial, nome_filial,
         data_prevista_devolucao, carga_inicial, observacao, registrado_por)
    VALUES (p_chave, p_tipo, c.matricula, c.nome, c.funcao, c.cod_filial, v_filial,
            CASE WHEN p_tipo = 'EMPRESTIMO' THEN p_data_prevista END, v_carga,
            nullif(trim(p_observacao), ''), p_usuario)
    RETURNING numero INTO v_numero;

    -- Trava as ferramentas sempre na mesma ordem (evita deadlock entre dois PCs).
    PERFORM 1 FROM ferramentas
     WHERE codigo IN (SELECT DISTINCT e->>'cod_ferramenta' FROM jsonb_array_elements(p_itens) e)
     ORDER BY codigo FOR UPDATE;

    FOR it IN SELECT * FROM jsonb_array_elements(p_itens) LOOP
        v_cod  := upper(trim(it->>'cod_ferramenta'));
        v_qtd  := coalesce((it->>'quantidade')::NUMERIC, 0);
        v_pat  := nullif(upper(trim(coalesce(it->>'patrimonio', ''))), '');
        v_cond := coalesce(nullif(it->>'condicao', ''), 'NOVA');
        IF v_cond NOT IN ('NOVA', 'USADA_BOA') THEN RAISE EXCEPTION 'Condição inválida: %', v_cond; END IF;
        IF v_qtd <= 0 THEN RAISE EXCEPTION 'Quantidade inválida para %.', v_cod; END IF;

        SELECT * INTO f FROM ferramentas WHERE codigo = v_cod;
        IF NOT FOUND THEN RAISE EXCEPTION 'Ferramenta % não encontrada.', v_cod; END IF;
        IF NOT f.ativo THEN RAISE EXCEPTION 'A ferramenta % está inativa.', f.codigo; END IF;
        v_saldo := coalesce(f.estoque, 0);

        IF f.controla_patrimonio THEN
            IF v_pat IS NULL THEN RAISE EXCEPTION 'Informe o patrimônio da ferramenta %.', f.codigo; END IF;
            IF v_qtd <> 1 THEN RAISE EXCEPTION 'Ferramenta com patrimônio vai uma unidade por linha (%).', f.codigo; END IF;
            IF v_carga THEN
                v_custo := coalesce((it->>'custo_unitario')::NUMERIC, f.custo_reposicao);
                IF v_custo IS NOT NULL AND v_custo < 0 THEN RAISE EXCEPTION 'Custo negativo em %.', f.codigo; END IF;
                IF EXISTS (SELECT 1 FROM patrimonios_ferramenta WHERE numero = v_pat) THEN
                    RAISE EXCEPTION 'O patrimônio % já está cadastrado: use a entrega normal.', v_pat;
                END IF;
                INSERT INTO patrimonios_ferramenta (numero, cod_ferramenta, custo_aquisicao, situacao, criado_por)
                VALUES (v_pat, f.codigo, v_custo, 'EM_POSSE', p_usuario);
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, patrimonio, termo_numero, observacao, usuario)
                VALUES ('ENTRADA', f.codigo, 1, v_custo, v_saldo + 1, v_pat, v_numero, 'Carga inicial (já estava com o técnico)', p_usuario),
                       ('SAIDA_TERMO', f.codigo, -1, v_custo, v_saldo, v_pat, v_numero, NULL, p_usuario);
            ELSE
                SELECT * INTO pt FROM patrimonios_ferramenta WHERE numero = v_pat FOR UPDATE;
                IF NOT FOUND THEN RAISE EXCEPTION 'Patrimônio % não cadastrado.', v_pat; END IF;
                IF pt.cod_ferramenta <> f.codigo THEN
                    RAISE EXCEPTION 'O patrimônio % pertence à ferramenta %, não a %.', v_pat, pt.cod_ferramenta, f.codigo;
                END IF;
                IF pt.situacao <> 'FERRAMENTARIA' THEN
                    RAISE EXCEPTION 'O patrimônio % não está disponível na ferramentaria (situação %).', v_pat, pt.situacao;
                END IF;
                IF v_saldo < 1 THEN RAISE EXCEPTION 'Saldo da ferramentaria insuficiente para %.', f.codigo; END IF;
                v_custo := coalesce(pt.custo_aquisicao, f.custo_medio, f.custo_reposicao);
                UPDATE patrimonios_ferramenta SET situacao = 'EM_POSSE' WHERE numero = v_pat;
                UPDATE ferramentas SET estoque = v_saldo - 1 WHERE codigo = f.codigo;
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, patrimonio, termo_numero, usuario)
                VALUES ('SAIDA_TERMO', f.codigo, -1, v_custo, v_saldo - 1, v_pat, v_numero, p_usuario);
            END IF;
        ELSE
            IF v_pat IS NOT NULL THEN
                RAISE EXCEPTION 'A ferramenta % não é controlada por patrimônio.', f.codigo;
            END IF;
            IF v_carga THEN
                v_custo := coalesce((it->>'custo_unitario')::NUMERIC, f.custo_reposicao);
                IF v_custo IS NOT NULL AND v_custo < 0 THEN RAISE EXCEPTION 'Custo negativo em %.', f.codigo; END IF;
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, termo_numero, observacao, usuario)
                VALUES ('ENTRADA', f.codigo, v_qtd, v_custo, v_saldo + v_qtd, v_numero, 'Carga inicial (já estava com o técnico)', p_usuario),
                       ('SAIDA_TERMO', f.codigo, -v_qtd, v_custo, v_saldo, v_numero, NULL, p_usuario);
            ELSE
                IF v_qtd > v_saldo THEN
                    RAISE EXCEPTION 'Saldo da ferramentaria insuficiente para % (disponível %, pedido %).',
                        f.codigo, v_saldo, v_qtd;
                END IF;
                v_custo := coalesce(f.custo_medio, f.custo_reposicao);
                UPDATE ferramentas SET estoque = v_saldo - v_qtd WHERE codigo = f.codigo;
                INSERT INTO movimentos_ferramentaria
                    (tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos, termo_numero, usuario)
                VALUES ('SAIDA_TERMO', f.codigo, -v_qtd, v_custo, v_saldo - v_qtd, v_numero, p_usuario);
            END IF;
        END IF;

        INSERT INTO posse_ferramenta
            (termo_origem, matricula, cod_ferramenta, descricao_ferramenta, patrimonio, quantidade,
             custo_unitario, condicao_entrega, modo, data_prevista_devolucao)
        VALUES (v_numero, c.matricula, f.codigo, f.descricao, v_pat, v_qtd,
                round(v_custo, 2), v_cond, p_tipo,
                CASE WHEN p_tipo = 'EMPRESTIMO' THEN p_data_prevista END);
    END LOOP;

    RETURN v_numero;
END;
$$;


--
-- Name: ferr_emitir_termos_lote(uuid, text, date, boolean, text, text, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_emitir_termos_lote(p_chave uuid, p_tipo text, p_data_prevista date, p_carga_inicial boolean, p_observacao text, p_usuario text, p_termos jsonb) RETURNS bigint[]
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_numeros  BIGINT[] := ARRAY[]::BIGINT[];
    v_numero   BIGINT;
    t          JSONB;
    v_i        INTEGER := 0;
    v_mat      TEXT;
    v_vistos   TEXT[] := ARRAY[]::TEXT[];
    v_nome     TEXT;
BEGIN
    IF p_chave IS NULL THEN RAISE EXCEPTION 'Chave de idempotência ausente.'; END IF;
    -- Duas chamadas simultâneas com a mesma chave: a segunda espera a primeira terminar.
    PERFORM pg_advisory_xact_lock(hashtext('ferr_lote:' || p_chave::TEXT));
    SELECT array_agg(numero ORDER BY numero) INTO v_numeros FROM termos_ferramenta WHERE lote = p_chave;
    IF v_numeros IS NOT NULL THEN RETURN v_numeros; END IF;
    v_numeros := ARRAY[]::BIGINT[];

    IF p_termos IS NULL OR jsonb_typeof(p_termos) <> 'array' OR jsonb_array_length(p_termos) = 0 THEN
        RAISE EXCEPTION 'Inclua ao menos um colaborador no lote.';
    END IF;
    IF jsonb_array_length(p_termos) > 300 THEN
        RAISE EXCEPTION 'Lote grande demais (máximo 300 colaboradores por vez).';
    END IF;

    FOR t IN SELECT * FROM jsonb_array_elements(p_termos) LOOP
        v_i := v_i + 1;
        v_mat := trim(coalesce(t->>'matricula', ''));
        IF v_mat = '' THEN RAISE EXCEPTION 'Há colaborador sem CPF no lote.'; END IF;
        IF v_mat = ANY (v_vistos) THEN
            RAISE EXCEPTION 'O colaborador % aparece duas vezes no lote.', v_mat;
        END IF;
        v_vistos := v_vistos || v_mat;
        SELECT nome INTO v_nome FROM colaboradores WHERE matricula = v_mat;

        BEGIN
            -- Chave própria de cada termo, derivada da chave do lote (determinística).
            v_numero := ferr_emitir_termo(
                md5(p_chave::TEXT || ':' || v_i::TEXT)::UUID, p_tipo, v_mat, p_data_prevista,
                p_carga_inicial, p_observacao, p_usuario, t->'itens');
        EXCEPTION WHEN OTHERS THEN
            RAISE EXCEPTION '%: %', coalesce(v_nome, v_mat), SQLERRM;
        END;

        UPDATE termos_ferramenta
           SET lote = p_chave,
               id_kit = nullif(t->>'id_kit', '')::BIGINT,
               nome_kit = nullif(trim(coalesce(t->>'nome_kit', '')), '')
         WHERE numero = v_numero;
        v_numeros := v_numeros || v_numero;
    END LOOP;

    RETURN v_numeros;
END;
$$;


--
-- Name: ferr_marcar_termo_assinado(bigint, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_marcar_termo_assinado(p_numero bigint, p_usuario text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE v_status TEXT;
BEGIN
    SELECT status INTO v_status FROM termos_ferramenta WHERE numero = p_numero FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Termo % não encontrado.', p_numero; END IF;
    IF v_status = 'ASSINADO' THEN RETURN v_status; END IF;
    IF v_status <> 'EMITIDO' THEN
        RAISE EXCEPTION 'O termo % está % e não pode ser marcado como assinado.', p_numero, v_status;
    END IF;
    UPDATE termos_ferramenta
       SET status = 'ASSINADO', assinado_em = now(), assinatura_registrada_por = p_usuario
     WHERE numero = p_numero;
    RETURN 'ASSINADO';
END;
$$;


--
-- Name: ferr_movimentar_ferramentaria(uuid, text, text, numeric, numeric, text[], text, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_movimentar_ferramentaria(p_chave uuid, p_cod_ferramenta text, p_tipo text, p_quantidade numeric, p_custo_unitario numeric, p_patrimonios text[], p_documento text, p_observacao text, p_usuario text) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
DECLARE
    f        ferramentas%ROWTYPE;
    v_saldo  NUMERIC;
    v_novo   NUMERIC;
    v_pat    TEXT;
    v_qtd_pat INTEGER;
    v_i      INTEGER;
BEGIN
    IF p_chave IS NULL THEN RAISE EXCEPTION 'Chave de idempotência ausente.'; END IF;
    IF coalesce(trim(p_usuario), '') = '' THEN RAISE EXCEPTION 'Usuário não informado.'; END IF;
    -- Duas chamadas simultâneas com a mesma chave: a segunda espera a primeira terminar.
    PERFORM pg_advisory_xact_lock(hashtext('ferr_mov:' || p_chave::TEXT));
    -- Já gravado (clique duplo ou repetição após queda de rede): devolve o saldo atual.
    IF EXISTS (SELECT 1 FROM movimentos_ferramentaria WHERE chave_idempotencia = p_chave) THEN
        SELECT estoque INTO v_saldo FROM ferramentas WHERE codigo = p_cod_ferramenta;
        RETURN v_saldo;
    END IF;

    SELECT * INTO f FROM ferramentas WHERE codigo = p_cod_ferramenta FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Ferramenta % não encontrada.', p_cod_ferramenta; END IF;
    IF NOT f.ativo THEN RAISE EXCEPTION 'A ferramenta % está inativa.', f.codigo; END IF;
    IF p_custo_unitario IS NOT NULL AND p_custo_unitario < 0 THEN
        RAISE EXCEPTION 'Custo unitário não pode ser negativo.';
    END IF;
    v_saldo := coalesce(f.estoque, 0);

    IF p_tipo = 'ENTRADA' THEN
        IF p_quantidade IS NULL OR p_quantidade <= 0 THEN
            RAISE EXCEPTION 'A quantidade da entrada deve ser maior que zero.';
        END IF;
        IF f.controla_patrimonio THEN
            v_qtd_pat := coalesce(array_length(p_patrimonios, 1), 0);
            IF p_quantidade <> trunc(p_quantidade) OR v_qtd_pat <> p_quantidade THEN
                RAISE EXCEPTION 'A ferramenta % é controlada por patrimônio: informe um número de patrimônio para cada unidade (% informados para quantidade %).',
                    f.codigo, v_qtd_pat, p_quantidade;
            END IF;
            v_novo := v_saldo;
            FOR v_i IN 1 .. v_qtd_pat LOOP
                v_pat := upper(trim(coalesce(p_patrimonios[v_i], '')));
                IF v_pat = '' THEN RAISE EXCEPTION 'Número de patrimônio vazio.'; END IF;
                IF EXISTS (SELECT 1 FROM patrimonios_ferramenta WHERE numero = v_pat) THEN
                    RAISE EXCEPTION 'O patrimônio % já está cadastrado.', v_pat;
                END IF;
                INSERT INTO patrimonios_ferramenta (numero, cod_ferramenta, custo_aquisicao, situacao, criado_por)
                VALUES (v_pat, f.codigo, p_custo_unitario, 'FERRAMENTARIA', p_usuario);
                v_novo := v_novo + 1;
                -- a chave vai só no 1º movimento (é única); os demais ficam no mesmo commit
                INSERT INTO movimentos_ferramentaria
                    (chave_idempotencia, tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos,
                     patrimonio, documento, observacao, usuario)
                VALUES (CASE WHEN v_i = 1 THEN p_chave END,
                        'ENTRADA', f.codigo, 1, p_custo_unitario, v_novo,
                        v_pat, nullif(trim(p_documento), ''), nullif(trim(p_observacao), ''), p_usuario);
            END LOOP;
        ELSE
            IF p_patrimonios IS NOT NULL AND array_length(p_patrimonios, 1) > 0 THEN
                RAISE EXCEPTION 'A ferramenta % não é controlada por patrimônio.', f.codigo;
            END IF;
            v_novo := v_saldo + p_quantidade;
            INSERT INTO movimentos_ferramentaria
                (chave_idempotencia, tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos,
                 documento, observacao, usuario)
            VALUES (p_chave, 'ENTRADA', f.codigo, p_quantidade, p_custo_unitario, v_novo,
                    nullif(trim(p_documento), ''), nullif(trim(p_observacao), ''), p_usuario);
        END IF;
        -- Custo médio ponderado, só com entradas que têm custo.
        -- v_saldo ainda é o saldo ANTES da entrada.
        IF p_custo_unitario IS NOT NULL THEN
            f.custo_medio := CASE
                WHEN f.custo_medio IS NULL OR v_saldo <= 0 THEN p_custo_unitario
                ELSE (v_saldo * f.custo_medio + p_quantidade * p_custo_unitario) / v_novo
            END;
        END IF;
        UPDATE ferramentas SET estoque = v_novo, custo_medio = f.custo_medio WHERE codigo = f.codigo;
        RETURN v_novo;

    ELSIF p_tipo = 'AJUSTE' THEN
        IF f.controla_patrimonio THEN
            RAISE EXCEPTION 'Ferramentas com patrimônio não recebem ajuste de quantidade: use entrada (novo patrimônio) ou a baixa por ocorrência.';
        END IF;
        IF p_quantidade IS NULL OR p_quantidade = 0 THEN
            RAISE EXCEPTION 'Informe a quantidade do ajuste (positiva ou negativa).';
        END IF;
        IF length(coalesce(trim(p_observacao), '')) < 5 THEN
            RAISE EXCEPTION 'Informe a justificativa do ajuste (mínimo 5 caracteres).';
        END IF;
        v_novo := v_saldo + p_quantidade;
        IF v_novo < 0 THEN
            RAISE EXCEPTION 'O ajuste deixaria o saldo negativo (saldo %, ajuste %).', v_saldo, p_quantidade;
        END IF;
        INSERT INTO movimentos_ferramentaria
            (chave_idempotencia, tipo, cod_ferramenta, quantidade, custo_unitario, saldo_apos,
             documento, observacao, usuario)
        VALUES (p_chave, 'AJUSTE', f.codigo, p_quantidade, f.custo_medio, v_novo,
                nullif(trim(p_documento), ''), trim(p_observacao), p_usuario);
        UPDATE ferramentas SET estoque = v_novo WHERE codigo = f.codigo;
        RETURN v_novo;
    END IF;

    RAISE EXCEPTION 'Tipo de movimento inválido: %', p_tipo;
END;
$$;


--
-- Name: ferr_movimentos_imutavel(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_movimentos_imutavel() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Única exceção: apagar dados de simulação (ferramentas com código TESTE_*),
    -- para a limpeza obrigatória após os testes reais (CHECKLIST, passo 3).
    IF TG_OP = 'DELETE' AND OLD.cod_ferramenta LIKE 'TESTE\_%' THEN
        RETURN OLD;
    END IF;
    RAISE EXCEPTION 'O registro de movimentos da ferramentaria não pode ser alterado nem apagado.';
END;
$$;


--
-- Name: ferr_salvar_kit(bigint, text, text, jsonb, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.ferr_salvar_kit(p_id bigint, p_nome text, p_funcao text, p_itens jsonb, p_usuario text) RETURNS bigint
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_id    BIGINT;
    v_nome  TEXT := trim(coalesce(p_nome, ''));
    it      JSONB;
    f       ferramentas%ROWTYPE;
    v_cod   TEXT;
    v_qtd   NUMERIC;
BEGIN
    IF coalesce(trim(p_usuario), '') = '' THEN RAISE EXCEPTION 'Usuário não informado.'; END IF;
    IF v_nome = '' THEN RAISE EXCEPTION 'Informe o nome do kit.'; END IF;
    IF p_itens IS NULL OR jsonb_typeof(p_itens) <> 'array' OR jsonb_array_length(p_itens) = 0 THEN
        RAISE EXCEPTION 'Inclua ao menos uma ferramenta no kit.';
    END IF;
    IF EXISTS (SELECT 1 FROM kits_ferramenta
                WHERE upper(nome) = upper(v_nome) AND (p_id IS NULL OR id <> p_id)) THEN
        RAISE EXCEPTION 'Já existe um kit com o nome %.', v_nome;
    END IF;

    IF p_id IS NULL THEN
        INSERT INTO kits_ferramenta (nome, funcao_sugerida, criado_por)
        VALUES (v_nome, nullif(trim(coalesce(p_funcao, '')), ''), p_usuario)
        RETURNING id INTO v_id;
    ELSE
        SELECT id INTO v_id FROM kits_ferramenta WHERE id = p_id FOR UPDATE;
        IF NOT FOUND THEN RAISE EXCEPTION 'Kit % não encontrado.', p_id; END IF;
        UPDATE kits_ferramenta
           SET nome = v_nome, funcao_sugerida = nullif(trim(coalesce(p_funcao, '')), ''),
               atualizado_por = p_usuario, atualizado_em = now()
         WHERE id = v_id;
        DELETE FROM kits_ferramenta_itens WHERE id_kit = v_id;
    END IF;

    FOR it IN SELECT * FROM jsonb_array_elements(p_itens) LOOP
        v_cod := upper(trim(coalesce(it->>'cod_ferramenta', '')));
        v_qtd := coalesce((it->>'quantidade')::NUMERIC, 0);
        SELECT * INTO f FROM ferramentas WHERE codigo = v_cod;
        IF NOT FOUND THEN RAISE EXCEPTION 'Ferramenta % não encontrada.', v_cod; END IF;
        IF NOT f.ativo THEN RAISE EXCEPTION 'A ferramenta % está inativa.', f.codigo; END IF;
        IF v_qtd <= 0 THEN RAISE EXCEPTION 'Quantidade inválida para %.', f.codigo; END IF;
        IF f.controla_patrimonio AND v_qtd <> trunc(v_qtd) THEN
            RAISE EXCEPTION 'A ferramenta % é controlada por número: a quantidade precisa ser inteira.', f.codigo;
        END IF;
        IF EXISTS (SELECT 1 FROM kits_ferramenta_itens WHERE id_kit = v_id AND cod_ferramenta = f.codigo) THEN
            RAISE EXCEPTION 'A ferramenta % aparece duas vezes no kit.', f.codigo;
        END IF;
        INSERT INTO kits_ferramenta_itens (id_kit, cod_ferramenta, quantidade)
        VALUES (v_id, f.codigo, v_qtd);
    END LOOP;

    RETURN v_id;
END;
$$;


--
-- Name: fn_estoque_cd_reativar_sob_demanda(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.fn_estoque_cd_reativar_sob_demanda() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.status_mix = 'INATIVO' AND COALESCE(NEW.estoque, 0) > 0 THEN
        NEW.status_mix := 'SOB_DEMANDA';
    END IF;
    RETURN NEW;
END;
$$;


--
-- Name: gerar_proximo_codigo_categoria(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_codigo_categoria() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max INTEGER;
BEGIN
    SELECT MAX(codigo) INTO v_max FROM categorias;
    IF v_max IS NULL THEN RETURN 10; END IF;
    RETURN v_max + 10;
END;
$$;


--
-- Name: gerar_proximo_codigo_fornecedor(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_codigo_fornecedor() RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max BIGINT;
BEGIN
    SELECT MAX(codigo::BIGINT) INTO v_max FROM fornecedores;
    IF v_max IS NULL THEN RETURN '40000001'; END IF;
    RETURN (v_max + 1)::TEXT;
END;
$$;


--
-- Name: gerar_proximo_codigo_material(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_codigo_material(p_prefixo text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max BIGINT;
BEGIN
    SELECT MAX(codigo::BIGINT) INTO v_max
    FROM materiais
    WHERE codigo LIKE p_prefixo || '%';

    IF v_max IS NULL THEN
        RETURN p_prefixo || '000001';
    END IF;
    RETURN (v_max + 1)::TEXT;
END;
$$;


--
-- Name: gerar_proximo_codigo_solicitacao_cadastro(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_codigo_solicitacao_cadastro() RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max BIGINT;
BEGIN
    SELECT MAX(codigo::BIGINT) INTO v_max FROM solicitacoes_cadastro;
    IF v_max IS NULL THEN RETURN '100000001'; END IF;
    RETURN (v_max + 1)::TEXT;
END;
$$;


--
-- Name: gerar_proximo_codigo_subconjunto(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_codigo_subconjunto() RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE v_max INTEGER;
BEGIN
    SELECT MAX(codigo) INTO v_max FROM subconjuntos;
    RETURN COALESCE(v_max, 0) + 10;
END; $$;


--
-- Name: gerar_proximo_numero_saida(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_numero_saida() RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max BIGINT;
BEGIN
    SELECT MAX(numero::BIGINT) INTO v_max FROM saidas;
    IF v_max IS NULL THEN RETURN '40000001'; END IF;
    RETURN (v_max + 1)::TEXT;
END;
$$;


--
-- Name: gerar_proximo_numero_solicitacao_compra(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.gerar_proximo_numero_solicitacao_compra() RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_max BIGINT;
BEGIN
    SELECT MAX(numero::BIGINT) INTO v_max FROM solicitacoes_compra;
    IF v_max IS NULL THEN RETURN '300000001'; END IF;
    RETURN (v_max + 1)::TEXT;
END;
$$;


--
-- Name: incrementar_estoque(text, double precision); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.incrementar_estoque(p_codigo text, p_quantidade double precision) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE materiais SET
        estoque = estoque + p_quantidade,
        indicador = CASE WHEN estoque_minimo > 0
            THEN ROUND(((estoque + p_quantidade) / estoque_minimo)::numeric, 2)::double precision
            ELSE 0 END
    WHERE codigo = p_codigo;
END;
$$;


--
-- Name: incrementar_estoque_cd(text, text, numeric); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.incrementar_estoque_cd(p_cod_material text, p_cod_cd text, p_quantidade numeric) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO estoque_cd (cod_material, cod_cd, estoque)
    VALUES (p_cod_material, p_cod_cd, p_quantidade)
    ON CONFLICT (cod_material, cod_cd)
    DO UPDATE SET estoque = estoque_cd.estoque + p_quantidade;
END;
$$;


--
-- Name: inv_concluir(integer, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inv_concluir(p_inventario_id integer, p_usuario text) RETURNS numeric
    LANGUAGE plpgsql
    AS $$
DECLARE
    inv inventarios%ROWTYPE;
    v_total INTEGER; v_certos INTEGER; v_acur NUMERIC;
BEGIN
    SELECT * INTO inv FROM inventarios WHERE id = p_inventario_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Inventário não encontrado.'; END IF;
    IF inv.status <> 'EM_REVISAO' THEN
        RAISE EXCEPTION 'Só é possível concluir inventário EM REVISÃO (status atual %).', inv.status;
    END IF;
    IF EXISTS (SELECT 1 FROM inventario_itens WHERE inventario_id = inv.id
                AND status NOT IN ('OK', 'AJUSTADO', 'IGNORADO')) THEN
        RAISE EXCEPTION 'Ainda há itens divergentes sem decisão.';
    END IF;
    SELECT count(*),
           count(*) FILTER (WHERE inv_dentro_tolerancia(qtd_contada, saldo_contagem,
                                                         inv.tolerancia_pct, inv.tolerancia_abs))
      INTO v_total, v_certos
      FROM inventario_itens WHERE inventario_id = inv.id;
    v_acur := CASE WHEN v_total > 0 THEN round(100.0 * v_certos / v_total, 1) ELSE 100 END;
    UPDATE inventarios
       SET status = 'CONCLUIDO', concluido_em = now(), concluido_por = p_usuario, acuracia = v_acur
     WHERE id = inv.id;
    INSERT INTO inventario_eventos (inventario_id, evento, usuario, detalhe)
    VALUES (inv.id, 'CONCLUIDO', p_usuario, format('Acurácia da 1ª contagem: %s%% (%s de %s itens)', v_acur, v_certos, v_total));
    RETURN v_acur;
END;
$$;


--
-- Name: inv_decidir_item(integer, text, text, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inv_decidir_item(p_item_id integer, p_acao text, p_usuario text, p_justificativa text DEFAULT NULL::text, p_recontador text DEFAULT NULL::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    it   inventario_itens%ROWTYPE;
    inv  inventarios%ROWTYPE;
    v_final NUMERIC; v_ref NUMERIC; v_delta NUMERIC;
    v_atual NUMERIC; v_novo NUMERIC; v_total NUMERIC; v_min NUMERIC;
BEGIN
    SELECT * INTO it FROM inventario_itens WHERE id = p_item_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Item de inventário não encontrado.'; END IF;
    SELECT * INTO inv FROM inventarios WHERE id = it.inventario_id FOR UPDATE;
    IF inv.status NOT IN ('ABERTO', 'EM_REVISAO') THEN
        RAISE EXCEPTION 'O inventário #% está %.', inv.id, inv.status;
    END IF;
    IF it.status <> 'DIVERGENTE' THEN
        RAISE EXCEPTION 'Só itens DIVERGENTES recebem decisão (item % está %).', it.cod_material, it.status;
    END IF;
    IF p_usuario = it.contado_por OR p_usuario = it.recontado_por THEN
        RAISE EXCEPTION 'Quem contou o item não pode decidir sobre ele (segregação de funções).';
    END IF;

    IF p_acao = 'RECONTAR' THEN
        IF it.qtd_recontada IS NOT NULL THEN
            RAISE EXCEPTION 'O item % já foi recontado. Decida entre ajustar ou ignorar.', it.cod_material;
        END IF;
        IF p_recontador IS NULL OR p_recontador = it.contado_por THEN
            RAISE EXCEPTION 'Escolha outra pessoa para recontar (não quem fez a 1ª contagem).';
        END IF;
        UPDATE inventario_itens
           SET status = 'RECONTAGEM', recontagem_responsavel = p_recontador, justificativa = p_justificativa
         WHERE id = p_item_id;
        UPDATE inventarios SET status = 'ABERTO' WHERE id = inv.id AND status = 'EM_REVISAO';
        INSERT INTO inventario_eventos (inventario_id, item_id, evento, usuario, detalhe)
        VALUES (inv.id, p_item_id, 'RECONTAGEM_PEDIDA', p_usuario,
                format('%s → recontar por %s. %s', it.cod_material, p_recontador, COALESCE(p_justificativa, '')));
        RETURN 'RECONTAGEM';

    ELSIF p_acao = 'IGNORAR' THEN
        IF length(trim(COALESCE(p_justificativa, ''))) < 5 THEN
            RAISE EXCEPTION 'Informe a justificativa para ignorar a divergência (mínimo 5 caracteres).';
        END IF;
        UPDATE inventario_itens
           SET status = 'IGNORADO', decidido_por = p_usuario, decidido_em = now(), justificativa = p_justificativa
         WHERE id = p_item_id;
        INSERT INTO inventario_eventos (inventario_id, item_id, evento, usuario, detalhe)
        VALUES (inv.id, p_item_id, 'IGNORADO', p_usuario, format('%s: %s', it.cod_material, p_justificativa));
        RETURN 'IGNORADO';

    ELSIF p_acao = 'AJUSTAR' THEN
        v_final := COALESCE(it.qtd_recontada, it.qtd_contada);
        v_ref   := CASE WHEN it.qtd_recontada IS NOT NULL THEN it.saldo_recontagem ELSE it.saldo_contagem END;
        v_delta := v_final - v_ref;

        SELECT COALESCE(estoque, 0) INTO v_atual FROM estoque_cd
         WHERE cod_material = it.cod_material AND cod_cd = inv.cod_cd FOR UPDATE;
        v_atual := COALESCE(v_atual, 0);
        v_novo := v_atual + v_delta;
        IF v_novo < 0 THEN
            RAISE EXCEPTION 'O ajuste deixaria o saldo negativo (atual %, ajuste %). Peça recontagem.', v_atual, v_delta;
        END IF;

        INSERT INTO estoque_cd (cod_material, cod_cd, estoque) VALUES (it.cod_material, inv.cod_cd, v_novo)
        ON CONFLICT (cod_material, cod_cd) DO UPDATE SET estoque = EXCLUDED.estoque;

        SELECT COALESCE(sum(estoque), 0) INTO v_total FROM estoque_cd WHERE cod_material = it.cod_material;
        SELECT COALESCE(estoque_minimo, 0) INTO v_min FROM materiais WHERE codigo = it.cod_material;
        UPDATE materiais
           SET estoque = v_total,
               indicador = CASE WHEN COALESCE(v_min, 0) > 0 THEN round(v_total / v_min, 2) ELSE 0 END
         WHERE codigo = it.cod_material;

        INSERT INTO log_alteracoes_estoque
            (cod_material, descricao, tipo, quantidade, estoque_antes, estoque_depois, usuario, filial, observacao)
        VALUES (it.cod_material, it.descricao, 'INVENTARIO', v_delta, v_atual, v_novo, p_usuario, inv.cod_cd,
                format('[CD %s] Inventário #%s: contado %s, sistema na contagem %s%s',
                       inv.cod_cd, inv.id, v_final, v_ref,
                       CASE WHEN p_justificativa IS NOT NULL AND p_justificativa <> '' THEN ' | ' || p_justificativa ELSE '' END));

        UPDATE inventario_itens
           SET status = 'AJUSTADO', ajuste = v_delta, decidido_por = p_usuario, decidido_em = now(),
               justificativa = p_justificativa
         WHERE id = p_item_id;
        INSERT INTO inventario_eventos (inventario_id, item_id, evento, usuario, detalhe)
        VALUES (inv.id, p_item_id, 'AJUSTADO', p_usuario,
                format('%s: saldo %s → %s (ajuste %s)', it.cod_material, v_atual, v_novo, v_delta));
        RETURN 'AJUSTADO';
    END IF;
    RAISE EXCEPTION 'Ação inválida: %', p_acao;
END;
$$;


--
-- Name: inv_dentro_tolerancia(numeric, numeric, numeric, numeric); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inv_dentro_tolerancia(p_contado numeric, p_saldo numeric, p_pct numeric, p_abs numeric) RETURNS boolean
    LANGUAGE sql IMMUTABLE
    AS $$
    SELECT abs(p_contado - p_saldo) <= GREATEST(COALESCE(p_abs, 0), abs(p_saldo) * COALESCE(p_pct, 0) / 100.0);
$$;


--
-- Name: inv_eventos_imutavel(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inv_eventos_imutavel() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    RAISE EXCEPTION 'A trilha de auditoria do inventário não pode ser alterada nem apagada.';
END;
$$;


--
-- Name: inv_registrar_contagem(integer, numeric, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.inv_registrar_contagem(p_item_id integer, p_qtd numeric, p_usuario text) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
    it   inventario_itens%ROWTYPE;
    inv  inventarios%ROWTYPE;
    v_saldo NUMERIC;
    v_status TEXT;
BEGIN
    IF p_qtd IS NULL OR p_qtd < 0 THEN
        RAISE EXCEPTION 'Quantidade contada inválida.';
    END IF;
    SELECT * INTO it FROM inventario_itens WHERE id = p_item_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Item de inventário não encontrado.'; END IF;
    SELECT * INTO inv FROM inventarios WHERE id = it.inventario_id FOR UPDATE;
    IF inv.status <> 'ABERTO' THEN
        RAISE EXCEPTION 'O inventário #% não está aberto para contagem (status %).', inv.id, inv.status;
    END IF;

    SELECT COALESCE(estoque, 0) INTO v_saldo
      FROM estoque_cd WHERE cod_material = it.cod_material AND cod_cd = inv.cod_cd;
    v_saldo := COALESCE(v_saldo, 0);

    IF it.status = 'PENDENTE' THEN
        IF p_usuario IS DISTINCT FROM inv.responsavel THEN
            RAISE EXCEPTION 'Este inventário está atribuído a %.', inv.responsavel;
        END IF;
        v_status := CASE WHEN inv_dentro_tolerancia(p_qtd, v_saldo, inv.tolerancia_pct, inv.tolerancia_abs)
                         THEN 'OK' ELSE 'DIVERGENTE' END;
        UPDATE inventario_itens
           SET qtd_contada = p_qtd, saldo_contagem = v_saldo, contado_por = p_usuario,
               contado_em = now(), status = v_status
         WHERE id = p_item_id;
        INSERT INTO inventario_eventos (inventario_id, item_id, evento, usuario, detalhe)
        VALUES (inv.id, p_item_id, 'CONTAGEM', p_usuario,
                format('%s: contado %s / sistema %s → %s', it.cod_material, p_qtd, v_saldo, v_status));
    ELSIF it.status = 'RECONTAGEM' THEN
        IF p_usuario IS DISTINCT FROM it.recontagem_responsavel THEN
            RAISE EXCEPTION 'A recontagem deste item está atribuída a %.', it.recontagem_responsavel;
        END IF;
        IF p_usuario = it.contado_por THEN
            RAISE EXCEPTION 'A recontagem precisa ser feita por outra pessoa.';
        END IF;
        v_status := CASE WHEN inv_dentro_tolerancia(p_qtd, v_saldo, inv.tolerancia_pct, inv.tolerancia_abs)
                         THEN 'OK' ELSE 'DIVERGENTE' END;
        UPDATE inventario_itens
           SET qtd_recontada = p_qtd, saldo_recontagem = v_saldo, recontado_por = p_usuario,
               recontado_em = now(), status = v_status
         WHERE id = p_item_id;
        INSERT INTO inventario_eventos (inventario_id, item_id, evento, usuario, detalhe)
        VALUES (inv.id, p_item_id, 'RECONTAGEM', p_usuario,
                format('%s: recontado %s / sistema %s → %s', it.cod_material, p_qtd, v_saldo, v_status));
    ELSE
        RAISE EXCEPTION 'O item % já foi contado (status %).', it.cod_material, it.status;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM inventario_itens
                    WHERE inventario_id = inv.id AND status IN ('PENDENTE', 'RECONTAGEM')) THEN
        UPDATE inventarios SET status = 'EM_REVISAO' WHERE id = inv.id;
        INSERT INTO inventario_eventos (inventario_id, evento, usuario, detalhe)
        VALUES (inv.id, 'ENVIADO_REVISAO', p_usuario, 'Todos os itens contados');
    END IF;
    RETURN v_status;
END;
$$;


--
-- Name: registrar_entrada_atomica(jsonb, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.registrar_entrada_atomica(p_registros jsonb, p_cod_cd text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    rec JSONB;
    v_cod_material TEXT;
    v_quantidade NUMERIC;
BEGIN
    -- 1. Inserir todos os registros de entrada (agora com campos SEM_NF)
    INSERT INTO entradas (
        numero_documento, data, data_lancamento,
        cod_filial, filial, cod_fornecedor, fornecedor,
        cod_material, descricao, quantidade,
        valor_unitario, valor_total, valor_total_nf,
        registrado_por, cod_cd, numero_solicitacao,
        tipo_entrada, motivo_categoria, justificativa_detalhe
    )
    SELECT
        r->>'numero_documento',
        (r->>'data')::DATE,
        (r->>'data_lancamento')::DATE,
        (r->>'cod_filial')::INT,
        r->>'filial',
        r->>'cod_fornecedor',
        r->>'fornecedor',
        r->>'cod_material',
        r->>'descricao',
        (r->>'quantidade')::NUMERIC,
        COALESCE(NULLIF(r->>'valor_unitario',''),'0')::NUMERIC,
        COALESCE(NULLIF(r->>'valor_total',''),'0')::NUMERIC,
        COALESCE(NULLIF(r->>'valor_total_nf',''),'0')::NUMERIC,
        r->>'registrado_por',
        r->>'cod_cd',
        NULLIF(r->>'numero_solicitacao', ''),
        COALESCE(NULLIF(r->>'tipo_entrada', ''), 'COM_NF'),
        NULLIF(r->>'motivo_categoria', ''),
        NULLIF(r->>'justificativa_detalhe', '')
    FROM jsonb_array_elements(p_registros) AS r;

    -- 2. Atualizar estoque global (materiais) para cada material único
    UPDATE materiais m
    SET
        estoque = m.estoque + totais.soma,
        indicador = CASE
            WHEN m.estoque_minimo > 0 THEN ROUND((m.estoque + totais.soma) / m.estoque_minimo, 2)
            ELSE 0
        END
    FROM (
        SELECT r->>'cod_material' AS codigo, SUM((r->>'quantidade')::NUMERIC) AS soma
        FROM jsonb_array_elements(p_registros) AS r
        GROUP BY r->>'cod_material'
    ) AS totais
    WHERE m.codigo = totais.codigo;

    -- 3. Atualizar estoque por CD (upsert atômico)
    INSERT INTO estoque_cd (cod_material, cod_cd, estoque)
    SELECT r->>'cod_material', p_cod_cd, SUM((r->>'quantidade')::NUMERIC)
    FROM jsonb_array_elements(p_registros) AS r
    GROUP BY r->>'cod_material'
    ON CONFLICT (cod_material, cod_cd)
    DO UPDATE SET estoque = estoque_cd.estoque + EXCLUDED.estoque;
END;
$$;


--
-- Name: registrar_saida_atomica(jsonb, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.registrar_saida_atomica(p_registros jsonb, p_numero text, p_cod_cd text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    rec JSONB;
    v_cod_material TEXT;
    v_quantidade NUMERIC;
    v_estoque_cd NUMERIC;
BEGIN
    -- 1. Validar saldo em cada CD (com lock para evitar race condition)
    FOR rec IN SELECT * FROM jsonb_array_elements(p_registros) LOOP
        v_cod_material := rec->>'cod_material';
        v_quantidade   := (rec->>'quantidade')::NUMERIC;

        SELECT COALESCE(estoque, 0) INTO v_estoque_cd
        FROM estoque_cd
        WHERE cod_material = v_cod_material AND cod_cd = p_cod_cd
        FOR UPDATE;

        IF COALESCE(v_estoque_cd, 0) < v_quantidade THEN
            RAISE EXCEPTION 'Estoque insuficiente no CD % para o material %. Disponível: %, Solicitado: %',
                p_cod_cd, v_cod_material, COALESCE(v_estoque_cd, 0), v_quantidade;
        END IF;
    END LOOP;

    -- 2. Inserir registros de saída (agora com dados do chamado)
    INSERT INTO saidas (
        numero, data, solicitante, cod_filial, filial,
        item, cod_material, descricao, cod_unidade, unidade,
        quantidade, atividade, registrado_por, cod_cd,
        numero_chamado, assunto_chamado, descricao_chamado, motivo_sem_chamado
    )
    SELECT
        p_numero,
        (rec->>'data')::DATE,
        rec->>'solicitante',
        (rec->>'cod_filial')::INT,
        rec->>'filial',
        (rec->>'item')::INT,
        rec->>'cod_material',
        rec->>'descricao',
        rec->>'cod_unidade',
        rec->>'unidade',
        (rec->>'quantidade')::NUMERIC,
        rec->>'atividade',
        rec->>'registrado_por',
        p_cod_cd,
        rec->>'numero_chamado',
        rec->>'assunto_chamado',
        rec->>'descricao_chamado',
        rec->>'motivo_sem_chamado'
    FROM jsonb_array_elements(p_registros) AS rec;

    -- 3. Decrementar estoque global
    UPDATE materiais m
    SET
        estoque = m.estoque - totais.soma,
        indicador = CASE
            WHEN m.estoque_minimo > 0 THEN ROUND((m.estoque - totais.soma) / m.estoque_minimo, 2)
            ELSE 0
        END
    FROM (
        SELECT rec->>'cod_material' AS codigo, SUM((rec->>'quantidade')::NUMERIC) AS soma
        FROM jsonb_array_elements(p_registros) AS rec
        GROUP BY rec->>'cod_material'
    ) AS totais
    WHERE m.codigo = totais.codigo;

    -- 4. Decrementar estoque por CD
    UPDATE estoque_cd
    SET estoque = estoque_cd.estoque - totais.soma
    FROM (
        SELECT rec->>'cod_material' AS codigo, SUM((rec->>'quantidade')::NUMERIC) AS soma
        FROM jsonb_array_elements(p_registros) AS rec
        GROUP BY rec->>'cod_material'
    ) AS totais
    WHERE estoque_cd.cod_material = totais.codigo AND estoque_cd.cod_cd = p_cod_cd;
END;
$$;


--
-- Name: resetar_sequencias(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.resetar_sequencias() RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    PERFORM setval('usuarios_id_seq', COALESCE((SELECT MAX(id) FROM usuarios), 0));
    PERFORM setval('historico_acessos_id_seq', COALESCE((SELECT MAX(id) FROM historico_acessos), 0));
    PERFORM setval('entradas_id_seq', COALESCE((SELECT MAX(id) FROM entradas), 0));
END;
$$;


--
-- Name: transferir_estoque_cd(text, text, text, numeric, text, text, text, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.transferir_estoque_cd(p_cod_material text, p_cod_cd_origem text, p_cod_cd_destino text, p_quantidade numeric, p_descricao text, p_data text, p_observacao text, p_registrado_por text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_estoque_origem NUMERIC := 0;
    v_estoque_minimo NUMERIC := 0;
    v_total NUMERIC := 0;
    v_indicador NUMERIC := 0;
BEGIN
    SELECT COALESCE(estoque, 0) INTO v_estoque_origem
    FROM estoque_cd
    WHERE cod_material = p_cod_material AND cod_cd = p_cod_cd_origem
    FOR UPDATE;
    v_estoque_origem := COALESCE(v_estoque_origem, 0);  -- sem linha no CD = saldo 0

    IF v_estoque_origem < p_quantidade THEN
        RAISE EXCEPTION 'Estoque insuficiente no CD %. Disponível: %, Solicitado: %',
            p_cod_cd_origem, v_estoque_origem, p_quantidade;
    END IF;

    UPDATE estoque_cd
    SET estoque = v_estoque_origem - p_quantidade
    WHERE cod_material = p_cod_material AND cod_cd = p_cod_cd_origem;

    INSERT INTO estoque_cd (cod_material, cod_cd, estoque)
    VALUES (p_cod_material, p_cod_cd_destino, p_quantidade)
    ON CONFLICT (cod_material, cod_cd)
    DO UPDATE SET estoque = estoque_cd.estoque + p_quantidade;

    INSERT INTO transferencias_cd (
        data, cod_material, descricao, quantidade,
        cd_origem, cd_destino, observacao, registrado_por
    ) VALUES (
        p_data, p_cod_material, p_descricao, p_quantidade,
        p_cod_cd_origem, p_cod_cd_destino, p_observacao, p_registrado_por
    );

    SELECT COALESCE(SUM(estoque), 0) INTO v_total
    FROM estoque_cd
    WHERE cod_material = p_cod_material;

    SELECT COALESCE(estoque_minimo, 0) INTO v_estoque_minimo
    FROM materiais
    WHERE codigo = p_cod_material;

    v_indicador := CASE WHEN v_estoque_minimo > 0 THEN ROUND(v_total / v_estoque_minimo, 2) ELSE 0 END;

    UPDATE materiais
    SET estoque = v_total, indicador = v_indicador
    WHERE codigo = p_cod_material;
END;
$$;


--
-- Name: apply_rls(jsonb, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.apply_rls(wal jsonb, max_record_bytes integer DEFAULT (1024 * 1024)) RETURNS SETOF realtime.wal_rls
    LANGUAGE plpgsql
    AS $$
declare
    -- Regclass of the table e.g. public.notes
    entity_ regclass = (quote_ident(wal ->> 'schema') || '.' || quote_ident(wal ->> 'table'))::regclass;

    -- I, U, D, T: insert, update ...
    action realtime.action = (
        case wal ->> 'action'
            when 'I' then 'INSERT'
            when 'U' then 'UPDATE'
            when 'D' then 'DELETE'
            else 'ERROR'
        end
    );

    -- Is row level security enabled for the table
    is_rls_enabled bool = relrowsecurity from pg_class where oid = entity_;

    subscriptions realtime.subscription[] = array_agg(subs)
        from
            realtime.subscription subs
        where
            subs.entity = entity_
            -- Filter by action early - only get subscriptions interested in this action
            -- action_filter column can be: '*' (all), 'INSERT', 'UPDATE', or 'DELETE'
            and (subs.action_filter = '*' or subs.action_filter = action::text);

    -- Subscription vars
    working_role regrole;
    working_selected_columns text[];
    claimed_role regrole;
    claims jsonb;

    subscription_id uuid;
    subscription_has_access bool;
    visible_to_subscription_ids uuid[] = '{}';

    -- structured info for wal's columns
    columns realtime.wal_column[];
    -- previous identity values for update/delete
    old_columns realtime.wal_column[];

    -- the same values as wal2json sent them, which is what filters compare against
    raw_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'columns') x;
    raw_old_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'identity') x;

    error_record_exceeds_max_size boolean = octet_length(wal::text) > max_record_bytes;

    -- Primary jsonb output for record
    output jsonb;

    -- Loop record for iterating unique roles (outer loop)
    role_record record;
    -- Loop record for iterating unique selected_columns within a role (inner loop)
    cols_record record;
    -- Subscription ids visible at the role level (before fanning out by selected_columns)
    visible_role_sub_ids uuid[] = '{}';

begin
    perform set_config('role', null, true);

    columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'columns') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    old_columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'identity') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    for role_record in
        select claims_role
        from (select distinct claims_role from unnest(subscriptions)) t
        order by claims_role::text
    loop
        working_role := role_record.claims_role;

        -- Update `is_selectable` for columns and old_columns (once per role)
        columns =
            array_agg(
                (
                    c.name,
                    c.type_name,
                    c.type_oid,
                    c.value,
                    c.is_pkey,
                    pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                )::realtime.wal_column
            )
            from
                unnest(columns) c;

        old_columns =
                array_agg(
                    (
                        c.name,
                        c.type_name,
                        c.type_oid,
                        c.value,
                        c.is_pkey,
                        pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                    )::realtime.wal_column
                )
                from
                    unnest(old_columns) c;

        if action <> 'DELETE' and count(1) = 0 from unnest(columns) c where c.is_pkey then
            -- Fan out 400 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 400: Bad Request, no primary key']
                )::realtime.wal_rls;
            end loop;

        -- The claims role does not have SELECT permission to the primary key of entity
        elsif action <> 'DELETE' and sum(c.is_selectable::int) <> count(1) from unnest(columns) c where c.is_pkey then
            -- Fan out 401 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 401: Unauthorized']
                )::realtime.wal_rls;
            end loop;

        else
            -- Create the prepared statement (once per role)
            if is_rls_enabled and action <> 'DELETE' then
                if (select 1 from pg_prepared_statements where name = 'walrus_rls_stmt' limit 1) > 0 then
                    deallocate walrus_rls_stmt;
                end if;
                execute realtime.build_prepared_statement_sql('walrus_rls_stmt', entity_, columns);
            end if;

            -- Collect all visible subscription IDs for this role (filter check + RLS check)
            visible_role_sub_ids = '{}';

            for subscription_id, claims in (
                    select
                        subs.subscription_id,
                        subs.claims
                    from
                        unnest(subscriptions) subs
                    where
                        subs.entity = entity_
                        and subs.claims_role = working_role
                        and (
                            realtime.is_visible_through_filters(raw_columns, subs.filters)
                            or (
                              action = 'DELETE'
                              and realtime.is_visible_through_filters(raw_old_columns, subs.filters)
                            )
                        )
            ) loop

                if not is_rls_enabled or action = 'DELETE' then
                    visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                else
                    -- Check if RLS allows the role to see the record
                    perform
                        -- Trim leading and trailing quotes from working_role because set_config
                        -- doesn't recognize the role as valid if they are included
                        set_config('role', trim(both '"' from working_role::text), true),
                        set_config('request.jwt.claims', claims::text, true);

                    execute 'execute walrus_rls_stmt' into subscription_has_access;

                    -- Reset the role on every FOR..LOOP batch execution.
                    -- The first batch of 10 rows is pre-fetched using the current connection role (PG internal behaviour)
                    -- then we have to reset it again otherwise it would use the role defined in the `set_config` above
                    -- to fetch the remaining rows when rows>10, which could be a user-defined role that lacks execution grants.
                    -- The flow is:
                    --   1. run batch with conn role
                    --   2. set_config working_role
                    --   3. execute walrus
                    --   4. reset role (revert)
                    --   5. repeat
                    perform set_config('role', null, true);

                    if subscription_has_access then
                        visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                    end if;
                end if;
            end loop;

            perform set_config('role', null, true);

            -- Inner loop: per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;

                output = jsonb_build_object(
                    'schema', wal ->> 'schema',
                    'table', wal ->> 'table',
                    'type', action,
                    'commit_timestamp', to_char(
                        ((wal ->> 'timestamp')::timestamptz at time zone 'utc'),
                        'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'
                    ),
                    'columns', (
                        select
                            jsonb_agg(
                                jsonb_build_object(
                                    'name', pa.attname,
                                    'type', pt.typname
                                )
                                order by pa.attnum asc
                            )
                        from
                            pg_attribute pa
                            join pg_type pt
                                on pa.atttypid = pt.oid
                            left join (
                                select unnest(conkey) as pkey_attnum
                                from pg_constraint
                                where conrelid = entity_ and contype = 'p'
                            ) pk on pk.pkey_attnum = pa.attnum
                        where
                            attrelid = entity_
                            and attnum > 0
                            and pg_catalog.has_column_privilege(working_role, entity_, pa.attname, 'SELECT')
                            and (working_selected_columns is null or pa.attname = any(working_selected_columns) or pk.pkey_attnum is not null)
                    )
                )
                -- Add "record" key for insert and update
                || case
                    when action in ('INSERT', 'UPDATE') then
                        jsonb_build_object(
                            'record',
                            (
                                select
                                    jsonb_object_agg(
                                        -- if unchanged toast, get column name and value from old record
                                        coalesce((c).name, (oc).name),
                                        case
                                            when (c).name is null then (oc).value
                                            else (c).value
                                        end
                                    )
                                from
                                    unnest(columns) c
                                    full outer join unnest(old_columns) oc
                                        on (c).name = (oc).name
                                where
                                    coalesce((c).is_selectable, (oc).is_selectable)
                                    and (working_selected_columns is null or coalesce((c).name, (oc).name) = any(working_selected_columns) or coalesce((c).is_pkey, (oc).is_pkey))
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                            )
                        )
                    else '{}'::jsonb
                end
                -- Add "old_record" key for update and delete
                || case
                    when action = 'UPDATE' then
                        jsonb_build_object(
                                'old_record',
                                (
                                    select jsonb_object_agg((c).name, (c).value)
                                    from unnest(old_columns) c
                                    where
                                        (c).is_selectable
                                        and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                        and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                )
                            )
                    when action = 'DELETE' then
                        jsonb_build_object(
                            'old_record',
                            (
                                select jsonb_object_agg((c).name, (c).value)
                                from unnest(old_columns) c
                                where
                                    (c).is_selectable
                                    and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                    and ( not is_rls_enabled or (c).is_pkey ) -- if RLS enabled, we can't secure deletes so filter to pkey
                            )
                        )
                    else '{}'::jsonb
                end;

                -- Filter visible_role_sub_ids to those matching the current selected_columns group
                visible_to_subscription_ids = coalesce(
                    (
                        select array_agg(s.subscription_id)
                        from unnest(subscriptions) s
                        where s.claims_role = working_role
                          and (s.selected_columns is not distinct from working_selected_columns)
                          and s.subscription_id = any(visible_role_sub_ids)
                    ),
                    '{}'::uuid[]
                );

                return next (
                    output,
                    is_rls_enabled,
                    visible_to_subscription_ids,
                    case
                        when error_record_exceeds_max_size then array['Error 413: Payload Too Large']
                        else '{}'
                    end
                )::realtime.wal_rls;
            end loop;

        end if;
    end loop;

    perform set_config('role', null, true);
end;
$$;


--
-- Name: authorize(text, text, text, text, text, text[], text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.authorize(role_name text, topic_name text, claims text, sub text, headers text, read_extensions text[], write_extensions text[], OUT read_allowed boolean[], OUT write_allowed boolean[]) RETURNS record
    LANGUAGE plpgsql
    AS $$
declare
  probe_ids uuid[];
  probe_inserted_at timestamp := now() at time zone 'utc';
  visible_ids uuid[];
  ext text;
  allowed boolean;
begin
  -- The probe inserts are rolled back, but they still give the transaction an xid, so it ends
  -- in a commit. Nothing durable was written, so skip waiting on the WAL flush and sync standbys.
  -- Set outside the block below, whose rollback would undo it.
  perform set_config('synchronous_commit', 'off', true);

  -- The RAISE at the end of this block rolls back everything in it.
  begin
    probe_ids := array(select gen_random_uuid() from unnest(read_extensions));

    insert into realtime.messages (id, topic, extension, inserted_at, updated_at)
    select p.id, topic_name, p.extension, probe_inserted_at, probe_inserted_at
    from unnest(probe_ids, read_extensions) as p(id, extension);

    perform set_config('role', role_name, true),
            set_config('realtime.topic', topic_name, true),
            set_config('request.jwt.claims', claims, true),
            set_config('request.jwt.claim.sub', sub, true),
            set_config('request.jwt.claim.role', role_name, true),
            set_config('request.headers', headers, true);

    -- One lookup for every probe, by the full primary key. Skipped without probes, so the
    -- SELECT policies are not planned for a write.
    if cardinality(probe_ids) > 0 then
      visible_ids := array(
        select m.id
        from realtime.messages m
        where m.inserted_at = probe_inserted_at
          and m.id = any(probe_ids));
    end if;

    read_allowed := array(
      select p.id = any(visible_ids)
      from unnest(probe_ids) with ordinality as p(id, n)
      order by p.n);

    write_allowed := '{}';

    foreach ext in array write_extensions loop
      begin
        insert into realtime.messages (topic, extension, inserted_at, updated_at)
        values (topic_name, ext, now() at time zone 'utc', now() at time zone 'utc');

        allowed := true;
      exception when insufficient_privilege then
        allowed := false;
      end;

      write_allowed := write_allowed || allowed;
    end loop;

    raise sqlstate 'RTA01';
  exception when sqlstate 'RTA01' then
    null;
  end;
end;
$$;


--
-- Name: broadcast_changes(text, text, text, text, text, record, record, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.broadcast_changes(topic_name text, event_name text, operation text, table_name text, table_schema text, new record, old record, level text DEFAULT 'ROW'::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    -- Declare a variable to hold the JSONB representation of the row
    row_data jsonb := '{}'::jsonb;
BEGIN
    IF level = 'STATEMENT' THEN
        RAISE EXCEPTION 'function can only be triggered for each row, not for each statement';
    END IF;
    -- Check the operation type and handle accordingly
    IF operation = 'INSERT' OR operation = 'UPDATE' OR operation = 'DELETE' THEN
        row_data := jsonb_build_object('old_record', OLD, 'record', NEW, 'operation', operation, 'table', table_name, 'schema', table_schema);
        PERFORM realtime.send (row_data, event_name, topic_name);
    ELSE
        RAISE EXCEPTION 'Unexpected operation type: %', operation;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to process the row: %', SQLERRM;
END;

$$;


--
-- Name: build_prepared_statement_sql(text, regclass, realtime.wal_column[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.build_prepared_statement_sql(prepared_statement_name text, entity regclass, columns realtime.wal_column[]) RETURNS text
    LANGUAGE sql
    AS $$
      /*
      Builds a sql string that, if executed, creates a prepared statement to
      tests retrive a row from *entity* by its primary key columns.
      Example
          select realtime.build_prepared_statement_sql('public.notes', '{"id"}'::text[], '{"bigint"}'::text[])
      */
          select
      'prepare ' || prepared_statement_name || ' as
          select
              exists(
                  select
                      1
                  from
                      ' || entity || '
                  where
                      ' || string_agg(quote_ident(pkc.name) || '=' || quote_nullable(pkc.value #>> '{}') , ' and ') || '
              )'
          from
              unnest(columns) pkc
          where
              pkc.is_pkey
          group by
              entity
      $$;


--
-- Name: cast(text, regtype); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime."cast"(val text, type_ regtype) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $$
declare
  res jsonb;
begin
  if type_::text = 'bytea' then
    return to_jsonb(val);
  end if;
  execute format('select to_jsonb(%L::'|| type_::text || ')', val) into res;
  return res;
end
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $$
/*
Casts *val_1* and *val_2* as type *type_* and check the *op* condition for truthiness
*/
declare
    op_symbol text = (
        case
            when op = 'eq' then '='
            when op = 'neq' then '!='
            when op = 'lt' then '<'
            when op = 'lte' then '<='
            when op = 'gt' then '>'
            when op = 'gte' then '>='
            when op = 'in' then '= any'
            else 'UNKNOWN OP'
        end
    );
    res boolean;
begin
    execute format(
        'select %L::'|| type_::text || ' ' || op_symbol
        || ' ( %L::'
        || (
            case
                when op = 'in' then type_::text || '[]'
                else type_::text end
        )
        || ')', val_1, val_2) into res;
    return res;
end;
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text, negate boolean) RETURNS boolean
    LANGUAGE plpgsql STABLE
    AS $$
declare
    op_symbol text;
    res boolean;
begin
    -- IS DISTINCT FROM / IS NOT DISTINCT FROM: infix, both sides typed literals
    if op = 'isdistinct' then
        execute format(
            'select %L::%s %s %L::%s',
            val_1,
            type_::text,
            case when negate then 'IS NOT DISTINCT FROM' else 'IS DISTINCT FROM' end,
            val_2,
            type_::text
        ) into res;
        return res;
    end if;

    -- IS requires a keyword RHS (NULL, TRUE, FALSE, UNKNOWN), not a typed literal
    if op = 'is' then
        if val_2 not in ('null', 'true', 'false', 'unknown') then
            raise exception 'invalid value for is filter: must be null, true, false, or unknown';
        end if;
        execute format(
            'select %L::%s %s %s',
            val_1,
            type_::text,
            case when negate then 'IS NOT' else 'IS' end,
            upper(val_2)
        ) into res;
        return res;
    end if;

    op_symbol = case
        when op = 'eq'    then '='
        when op = 'neq'   then '!='
        when op = 'lt'    then '<'
        when op = 'lte'   then '<='
        when op = 'gt'    then '>'
        when op = 'gte'   then '>='
        when op = 'in'    then '= any'
        when op = 'like'   then 'LIKE'
        when op = 'ilike'  then 'ILIKE'
        when op = 'match'  then '~'
        when op = 'imatch' then '~*'
        else null
    end;

    if op_symbol is null then
        raise exception 'unsupported equality operator: %', op::text;
    end if;

    execute format(
        'select %L::%s %s (%L::%s)',
        val_1,
        type_::text,
        op_symbol,
        val_2,
        case when op = 'in' then type_::text || '[]' else type_::text end
    ) into res;

    return case when negate then not res else res end;
end;
$$;


--
-- Name: filters_hash(realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.filters_hash(filters realtime.user_defined_filter[]) RETURNS bytea
    LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
    AS $$
  select pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 0))
      || pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 1))
$$;


--
-- Name: is_visible_through_filters(realtime.wal_column[], realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.is_visible_through_filters(columns realtime.wal_column[], filters realtime.user_defined_filter[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
    select
        filters is null
        or array_length(filters, 1) is null
        or coalesce(
            count(col.name) = count(1)
            and sum(
                realtime.check_equality_op(
                    op:=f.op,
                    type_:=coalesce(col.type_oid::regtype, col.type_name::regtype),
                    val_1:=col.value #>> '{}',
                    val_2:=f.value,
                    negate:=coalesce(f.negate, false)
                )::int
            ) filter (where col.name is not null) = count(col.name),
            false
        )
    from
        unnest(filters) f
        left join unnest(columns) col
            on f.column_name = col.name;
$$;


--
-- Name: list_changes(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures pg_logical_slot_get_changes is called exactly once
  w2j AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         pg_logical_slot_get_changes(
           slot_name, null, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM w2j
    WHERE w2j.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM w2j,
         realtime.apply_rls(
           wal := w2j.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE w2j.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: list_changes_sync(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes_sync(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures the slot is read exactly once.
  consumed AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         realtime.settled_changes(
           slot_name, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM consumed
    WHERE consumed.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM consumed,
         realtime.apply_rls(
           wal := consumed.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE consumed.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: quote_wal2json(regclass); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.quote_wal2json(entity regclass) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  SELECT
    realtime.wal2json_escape_identifier(nsp.nspname::text)
    || '.'
    || realtime.wal2json_escape_identifier(pc.relname::text)
  FROM pg_class pc
  JOIN pg_namespace nsp ON pc.relnamespace = nsp.oid
  WHERE pc.oid = entity
$$;


--
-- Name: send(jsonb, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send(payload jsonb, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
  final_payload jsonb;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    -- Add the generated UUID as 'id' to object payloads that don't have one
    IF jsonb_typeof(payload) <> 'object' OR payload ? 'id' THEN
      final_payload := payload;
    ELSE
      final_payload := jsonb_set(payload, '{id}', to_jsonb(generated_id));
    END IF;

    -- Set the topic configuration
    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, payload, event, topic, private, extension)
    VALUES (generated_id, final_payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: send_binary(bytea, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send_binary(payload bytea, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, binary_payload, event, topic, private, extension)
    VALUES (generated_id, payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: settled_changes(name, integer, text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.settled_changes(slot_name name, max_changes integer, VARIADIC opts text[]) RETURNS TABLE(lsn pg_lsn, xid xid, data text)
    LANGUAGE plpgsql
    AS $$
declare
  upto pg_lsn;
  total bigint;
  xids xid[];
  starts bigint[];
  snapshot pg_snapshot;
  running_xids xid[];
  xmax_age int;
  cut bigint;
begin
  -- Each statement in a volatile function takes its own snapshot, which is what lets the
  -- check below see a writer that was still in flight when the peek ran. Under REPEATABLE
  -- READ the snapshot never advances, so a deferred change would never be released.
  if current_setting('transaction_isolation') <> 'read committed' then
    raise exception 'realtime.settled_changes requires READ COMMITTED';
  end if;

  -- The peek and the read below cover the same WAL, so the read cannot reach a commit the
  -- check never saw.
  upto := pg_current_wal_flush_lsn();

  -- One entry per transaction, in commit order: its xid and the position of its first
  -- change. The peek uses the caller's own options, so max_changes counts exactly what the
  -- read counts. A non-transactional logical message is emitted as soon as it is decoded,
  -- tagged with the xid of whatever transaction wrote it, so it does not mark where that
  -- transaction starts.
  select coalesce(sum(g.n), 0),
         array_agg(g.x order by g.first) filter (where g.first is not null),
         array_agg(g.first order by g.first) filter (where g.first is not null)
    into total, xids, starts
    from (
      select p.xid as x, count(*) as n,
             min(p.ord) filter (where not case
               when starts_with(p.data, '{"action":"M"') then (p.data::jsonb->>'transactional')::boolean is false
               else false
             end) as first
      from pg_logical_slot_peek_changes(slot_name, upto, max_changes, variadic opts)
           with ordinality as p(lsn, xid, data, ord)
      group by p.xid
    ) g;

  -- Nothing for the caller, but the slot still has to move past what the peek covered.
  if total = 0 then
    perform pg_replication_slot_advance(slot_name, upto);
    return;
  end if;

  if xids is not null then
    -- Taken after the peek is materialized, so a writer that was still in flight during
    -- decoding is guaranteed to show up here.
    snapshot := pg_current_snapshot();

    -- A commit record reaches the WAL before the writer leaves the proc array, so a change
    -- can be decoded while its row is invisible. apply_rls would resolve a policy against a
    -- row it cannot see and authorize it for nobody, while the read consumed it regardless.
    --
    -- xip lists transactions running when the snapshot was taken. It does not cover a writer
    -- whose xid sits at or beyond xmax, which never appears there, so the horizon is checked
    -- too. age() counts backwards from the current xid and so compares correctly across
    -- wraparound.
    select coalesce(array_agg(running.x::xid), array[]::xid[])
      into running_xids
      from pg_snapshot_xip(snapshot) running(x);
    xmax_age := age(pg_snapshot_xmax(snapshot)::xid);

    select min(u.s) into cut
      from unnest(xids, starts) as u(x, s)
      where u.x = any(running_xids) or age(u.x) <= xmax_age;
  end if;

  -- The read stops right after the commit that brings its count to upto_nchanges, so the
  -- count of changes in front of the first unsettled transaction stops it just before that
  -- transaction.
  if cut is null then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, max_changes, variadic opts) p;
  elsif cut > 1 then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, (cut - 1)::int, variadic opts) p;
  end if;
end;
$$;


--
-- Name: subscription_check_filters(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.subscription_check_filters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare
    col_names text[] = coalesce(
            array_agg(a.attname order by a.attnum),
            '{}'::text[]
        )
        from
            pg_catalog.pg_attribute a
        where
            a.attrelid = new.entity
            and a.attnum > 0
            and not a.attisdropped
            and pg_catalog.has_column_privilege(
                (new.claims ->> 'role'),
                a.attrelid,
                a.attnum,
                'SELECT'
            );
    filter realtime.user_defined_filter;
    col_type regtype;
    in_val jsonb;
    selected_col text;
begin
    for filter in select * from unnest(new.filters) loop
        if not filter.column_name = any(col_names) then
            raise exception 'invalid column for filter %', filter.column_name;
        end if;

        col_type = (
            select atttypid::regtype
            from pg_catalog.pg_attribute
            where attrelid = new.entity
                  and attname = filter.column_name
        );
        if col_type is null then
            raise exception 'failed to lookup type for column %', filter.column_name;
        end if;

        if filter.op = 'in'::realtime.equality_op then
            in_val = realtime.cast(filter.value, (col_type::text || '[]')::regtype);
            if coalesce(jsonb_array_length(in_val), 0) > 100 then
                raise exception 'too many values for `in` filter. Maximum 100';
            end if;
        elsif filter.op = 'is'::realtime.equality_op then
            -- `is` requires a keyword RHS rather than a typed literal
            if filter.value not in ('null', 'true', 'false', 'unknown') then
                raise exception 'invalid value for is filter: must be null, true, false, or unknown';
            end if;
            -- IS NULL works for any type, but IS TRUE/FALSE/UNKNOWN require a boolean
            -- operand. Reject the non-null keywords on non-boolean columns here so they
            -- don't abort apply_rls at WAL time.
            if filter.value <> 'null' and col_type <> 'boolean'::regtype then
                raise exception 'is % filter requires a boolean column, got %', filter.value, col_type::text;
            end if;
        elsif filter.op in ('like'::realtime.equality_op, 'ilike'::realtime.equality_op) then
            -- like/ilike apply the text pattern operator (~~); reject column types that
            -- have no such operator instead of failing at WAL time
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = '~~' and oprleft = col_type
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
        elsif filter.op in ('match'::realtime.equality_op, 'imatch'::realtime.equality_op) then
            -- match/imatch apply the regex operators ~ / ~*; reject column types that have
            -- no such operator (e.g. integer) instead of failing at WAL time, mirroring the
            -- like/ilike guard above.
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = case when filter.op = 'imatch'::realtime.equality_op then '~*' else '~' end
                  and oprleft = col_type
                  and oprright = col_type
                  and oprresult = 'boolean'::regtype
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
            -- validate the regex eagerly so a bad pattern is rejected here, not inside
            -- apply_rls where it would abort the WAL stream for the entity
            begin
                perform '' ~ filter.value;
            exception when others then
                raise exception 'invalid regular expression for % filter: %', filter.op::text, sqlerrm;
            end;
        else
            -- eq/neq/lt/lte/gt/gte: value must be coercable to the type
            perform realtime.cast(filter.value, col_type);
        end if;
    end loop;

    if new.selected_columns is not null then
        for selected_col in select * from unnest(new.selected_columns) loop
            if not selected_col = any(col_names) then
                raise exception 'invalid column for select %', selected_col;
            end if;
        end loop;
    end if;

    -- Apply consistent order to filters so the unique constraint can't be tricked by a
    -- different filter order. negate is part of the sort key.
    new.filters = coalesce(
        array_agg(f order by f.column_name, f.op, f.value, f.negate),
        '{}'
    ) from unnest(new.filters) f;

    -- Normalize selected_columns order so ARRAY['a','b'] and ARRAY['b','a'] are treated
    -- as the same subscription group in apply_rls. Preserve an empty array as '{}'
    -- ("primary keys only") so it stays distinct from NULL ("all columns"); array_agg
    -- over an empty set would otherwise collapse '{}' back to NULL.
    if new.selected_columns is not null then
        new.selected_columns = coalesce(
            (
                select array_agg(c order by c)
                from unnest(new.selected_columns) c
            ),
            '{}'::text[]
        );
    end if;

    return new;
end;
$$;


--
-- Name: to_regrole(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.to_regrole(role_name text) RETURNS regrole
    LANGUAGE sql IMMUTABLE
    AS $$ select role_name::regrole $$;


--
-- Name: topic(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.topic() RETURNS text
    LANGUAGE sql STABLE
    AS $$
select nullif(current_setting('realtime.topic', true), '')::text;
$$;


--
-- Name: wal2json_escape_identifier(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.wal2json_escape_identifier(name text) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  -- Prefix `\`, `,`, `.`, and any whitespace with `\`
  SELECT regexp_replace(name, '([\\,.[:space:]])', '\\\1', 'g')
$$;


--
-- Name: allow_any_operation(text[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_any_operation(expected_operations text[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT CASE
      WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
      ELSE raw_operation
    END AS current_operation
    FROM current_operation
  )
  SELECT EXISTS (
    SELECT 1
    FROM normalized n
    CROSS JOIN LATERAL unnest(expected_operations) AS expected_operation
    WHERE expected_operation IS NOT NULL
      AND expected_operation <> ''
      AND n.current_operation = CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END
  );
$$;


--
-- Name: allow_only_operation(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_only_operation(expected_operation text) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT
      CASE
        WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
        ELSE raw_operation
      END AS current_operation,
      CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END AS requested_operation
    FROM current_operation
  )
  SELECT CASE
    WHEN requested_operation IS NULL OR requested_operation = '' THEN FALSE
    ELSE COALESCE(current_operation = requested_operation, FALSE)
  END
  FROM normalized;
$$;


--
-- Name: can_insert_object(text, text, uuid, jsonb); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.can_insert_object(bucketid text, name text, owner uuid, metadata jsonb) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


--
-- Name: delete_lifecycle_objects(uuid[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_lifecycle_objects(object_ids uuid[]) RETURNS TABLE(id uuid, is_delete_marker boolean, metadata jsonb)
    LANGUAGE plpgsql
    AS $$
DECLARE
    object_id uuid;
    deleted_row storage.objects%ROWTYPE;
    deleted_ids uuid[];
    deleted_markers boolean[];
    deleted_metadata jsonb[];
    bulk_deleted boolean := false;
BEGIN
    -- Surface pre-existing deferred violations instead of treating them as blocked rows.
    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM set_config('storage.allow_delete_query', 'true', true);

    -- One subxact keeps the subxid cache from overflowing; rows return only once it commits.
    BEGIN
        WITH deleted AS (
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = ANY(object_ids) AND object_row.archived_at IS NOT NULL
              RETURNING object_row.id, object_row.is_delete_marker, object_row.metadata
        )
        SELECT array_agg(deleted.id), array_agg(deleted.is_delete_marker), array_agg(deleted.metadata)
          INTO deleted_ids, deleted_markers, deleted_metadata
          FROM deleted;
        bulk_deleted := true;
    EXCEPTION
        WHEN OTHERS THEN
            -- User triggers may use insufficient_privilege to block a row.
            IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                RAISE;
            END IF;
    END;
    IF bulk_deleted THEN
        RETURN QUERY SELECT * FROM unnest(deleted_ids, deleted_markers, deleted_metadata);
        RETURN;
    END IF;

    FOREACH object_id IN ARRAY object_ids LOOP
        BEGIN
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = object_id AND object_row.archived_at IS NOT NULL
              RETURNING object_row.* INTO deleted_row;
            IF FOUND THEN
                id := deleted_row.id;
                is_delete_marker := deleted_row.is_delete_marker;
                metadata := deleted_row.metadata;
                RETURN NEXT;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
$$;


--
-- Name: enforce_bucket_lifecycle_service_role(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_lifecycle_service_role() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
  IF current_user::text IS DISTINCT FROM TG_ARGV[0] THEN
    -- Keep this check AFTER caller RLS accepts the proposed row. The API
    -- recognizes this exact signal after rolling back its permission probe.
    RAISE EXCEPTION 'bucket control columns may only be changed by the configured storage service role'
      USING ERRCODE = 'PST01',
            SCHEMA = TG_TABLE_SCHEMA,
            TABLE = TG_TABLE_NAME,
            CONSTRAINT = TG_NAME;
  END IF;

  RETURN NULL;
END;
$$;


--
-- Name: enforce_bucket_name_length(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_name_length() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    if length(new.name) > 100 then
        raise exception 'bucket name "%" is too long (% characters). Max is 100.', new.name, length(new.name);
    end if;
    return new;
end;
$$;


--
-- Name: enforce_versioning_status_transition(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_versioning_status_transition() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.versioning_status = OLD.versioning_status THEN
        RETURN NEW;
    END IF;

    IF NEW.versioning_status = 'DISABLED' OR
       (OLD.versioning_status = 'DISABLED' AND NEW.versioning_status = 'SUSPENDED') THEN
        RAISE EXCEPTION 'Cannot transition bucket versioning status from % to %',
            OLD.versioning_status, NEW.versioning_status;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: extension(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.extension(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
    _filename text;
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Get the last path segment (the actual filename)
    SELECT _parts[array_length(_parts, 1)] INTO _filename;
    -- Extract extension: reverse, split on '.', then reverse again
    RETURN reverse(split_part(reverse(_filename), '.', 1));
END
$$;


--
-- Name: filename(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.filename(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    SELECT string_to_array(name, '/') INTO _parts;
    RETURN _parts[array_length(_parts, 1)];
END
$$;


--
-- Name: foldername(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.foldername(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Return everything except the last segment
    RETURN _parts[1 : array_length(_parts,1) - 1];
END
$$;


--
-- Name: get_common_prefix(text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_common_prefix(p_key text, p_prefix text, p_delimiter text) RETURNS text
    LANGUAGE sql IMMUTABLE
    AS $$
SELECT CASE
    WHEN p_delimiter <> ''
         AND position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1)) > 0
    THEN left(
        p_key,
        length(p_prefix)
            + position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1))
            + length(p_delimiter) - 1
    )
    ELSE NULL
END;
$$;


--
-- Name: get_size_by_bucket(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_size_by_bucket(noncurrent_versions text DEFAULT 'include'::text, delete_markers text DEFAULT 'include'::text) RETURNS TABLE(size bigint, bucket_id text)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'include');
    delete_markers := COALESCE(delete_markers, 'include');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'include';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'include';
    END IF;

    return query
        select sum((metadata->>'size')::bigint)::bigint as size, obj.bucket_id
        from "storage".objects as obj
        where (noncurrent_versions != 'exclude' OR obj.archived_at IS NULL)
          and (noncurrent_versions != 'only' OR obj.archived_at IS NOT NULL)
          and (delete_markers != 'exclude' OR NOT obj.is_delete_marker)
          and (delete_markers != 'only' OR obj.is_delete_marker)
        group by obj.bucket_id;
END
$$;


--
-- Name: list_multipart_uploads_with_delimiter(text, text, text, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, next_key_token text DEFAULT ''::text, next_upload_token text DEFAULT ''::text, raw_prefix_param text DEFAULT NULL::text) RETURNS TABLE(key text, id text, created_at timestamp with time zone)
    LANGUAGE sql STABLE
    AS $_$
WITH candidates AS (
    SELECT
        upload.key AS object_key,
        CASE
            WHEN position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0
            THEN left(
                upload.key,
                length(coalesce($7, $2))
                    + position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1))
                    + length($3) - 1
            )
            ELSE upload.key
        END AS result_key,
        upload.id,
        upload.created_at,
        position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0 AS is_common_prefix
    FROM storage.s3_multipart_uploads AS upload
    WHERE upload.bucket_id = $1
      AND upload.key COLLATE "C" LIKE $2 || '%'
), filtered AS (
    SELECT candidate.*
    FROM candidates AS candidate
    WHERE $5 = ''
       OR candidate.result_key COLLATE "C" > $5
       OR (
           candidate.result_key COLLATE "C" = $5
           AND NOT candidate.is_common_prefix
           AND $6 <> ''
           -- A completed or aborted marker repeats the remaining same-key uploads.
           AND COALESCE(
               (candidate.created_at, candidate.id COLLATE "C") > (
                   SELECT marker.created_at, marker.id COLLATE "C"
                   FROM storage.s3_multipart_uploads AS marker
                   WHERE marker.bucket_id = $1
                     AND marker.key COLLATE "C" = $5
                     AND marker.id = $6
               ),
               TRUE
           )
       )
), ranked AS (
    SELECT
        filtered.*,
        row_number() OVER (
            PARTITION BY filtered.result_key COLLATE "C"
            ORDER BY filtered.created_at, filtered.id COLLATE "C"
        ) AS prefix_rank
    FROM filtered
)
SELECT ranked.result_key, ranked.id, ranked.created_at
FROM ranked
WHERE NOT ranked.is_common_prefix OR ranked.prefix_rank = 1
ORDER BY ranked.result_key COLLATE "C", ranked.created_at, ranked.id COLLATE "C"
LIMIT $4;
$_$;


--
-- Name: list_objects_with_delimiter(text, text, text, integer, text, text, text, text, text, timestamp with time zone, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_objects_with_delimiter(_bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, start_after text DEFAULT ''::text, next_token text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, next_token_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, next_token_version text DEFAULT ''::text) RETURNS TABLE(name text, id uuid, metadata jsonb, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;

    -- Configuration
    v_is_asc BOOLEAN;
    v_prefix TEXT;
    v_start TEXT;
    v_start_relative TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;

    -- true when noncurrent_versions can return >1 row per name; keeps them
    -- ordered most-recent-first and lets pagination resume mid-key
    v_multi_row BOOLEAN;
    v_name_order TEXT;
    v_exact_range_predicate TEXT;
    v_strict_range_predicate TEXT;
    v_inclusive_range_predicate TEXT;

    -- Seek state for the current name. archived_at is normalized to JavaScript's
    -- millisecond precision and version breaks ties within the same millisecond.
    -- Current rows use 'infinity'; NULL means no tiebreak has been established.
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_cursor_is_folder BOOLEAN;
    v_count INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_batch_query_strict TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_is_asc := lower(coalesce(sort_order, 'asc')) = 'asc';
    v_prefix := coalesce(prefix_param, '');
    v_start := CASE WHEN coalesce(next_token, '') <> '' THEN next_token ELSE coalesce(start_after, '') END;
    v_file_batch_size := LEAST(GREATEST(max_keys * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');
    v_name_order := CASE WHEN v_is_asc THEN 'ASC' ELSE 'DESC' END;

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Calculate upper bound for prefix filtering (bytewise, using COLLATE "C")
    IF v_prefix = '' THEN
        v_upper_bound := NULL;
    ELSE
        v_upper_bound := left(v_prefix, -1) || chr(ascii(right(v_prefix, 1)) + 1);
    END IF;

    -- Keep caller-provided cursors inside the requested prefix range.
    IF v_start <> '' AND v_upper_bound IS NOT NULL THEN
        IF v_is_asc THEN
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                v_start := '';
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                RETURN;
            END IF;
        ELSE
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                RETURN;
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                v_start := '';
            END IF;
        END IF;
    END IF;

    v_start_relative := substring(v_start FROM length(v_prefix) + 1);

    -- Direction affects only the indexed name range and its ordering. Cursor
    -- state transitions and within-key version ordering stay shared.
    IF v_is_asc THEN
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" > $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" >= $2';
        IF v_upper_bound IS NOT NULL THEN
            v_exact_range_predicate := 'o.name COLLATE "C" < $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" < $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" < $3';
        END IF;
    ELSE
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" < $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" < $2';
        IF v_prefix <> '' THEN
            v_exact_range_predicate := 'o.name COLLATE "C" >= $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" >= $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" >= $3';
        END IF;
    END IF;

    -- Build batch query (dynamic SQL - called infrequently, amortized over many rows)
    -- The multi-row order matches the externally serialized cursor exactly:
    -- archived_at at millisecond precision, then version as the final tiebreak.
    --
    -- When v_multi_row, the seek is a keyset tuple comparison ("name > $2 OR
    -- (name = $2 AND tiebreak)") - Postgres won't split that OR into indexable
    -- form (confirmed even with fully literal values), so as one WHERE clause
    -- it forces a full bucket scan filtered row-by-row. Splitting it into two
    -- independently-indexable branches (exact name match with the tiebreak
    -- filter, vs. strictly-past names) combined with UNION ALL lets each
    -- branch keep name as a real index condition; the outer ORDER BY/LIMIT
    -- re-merges them into the same page the single query used to produce.
    IF v_multi_row THEN
        v_batch_query := format(
            $sql$
            SELECT *
            FROM (
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND o.name COLLATE "C" = $2
                      AND %s
                      AND NOT $7::boolean
                      AND (
                          $5::timestamptz IS NULL
                          OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < $5
                          OR (
                              COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = $5
                              AND COALESCE(o.version, '') > $6
                          )
                      )
                      %s
                    ORDER BY
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
                UNION ALL
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND %s
                      %s
                    ORDER BY
                        o.name COLLATE "C" %s,
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
            ) sub
            ORDER BY
                sub.name COLLATE "C" %s,
                COALESCE(date_trunc('milliseconds', sub.archived_at), 'infinity'::timestamptz) DESC,
                COALESCE(sub.version, '') ASC
            LIMIT $4
            $sql$,
            v_exact_range_predicate,
            v_version_filter,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order,
            v_name_order
        );
    ELSE
        v_batch_query := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_inclusive_range_predicate,
            v_version_filter,
            v_name_order
        );

        -- Strict counterpart of the query above: used once the single-row
        -- ASC batch advance (below) has left v_next_seek pointing at the
        -- last row already emitted, so an inclusive predicate would
        -- re-match it forever. Only single-row mode ever sets strict mode,
        -- so this variant is never needed when v_multi_row.
        v_batch_query_strict := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order
        );
    END IF;

    -- The static peek predicates cannot use the partial delete-marker index
    -- once PL/pgSQL switches to a generic plan because whether
    -- is_delete_marker is required remains parameter-dependent. Reuse the
    -- already-specialized batch query with a one-row limit for this sparse
    -- filter so the plan sees a literal `o.is_delete_marker` predicate.
    IF delete_markers = 'only' THEN
        v_delete_marker_peek_query :=
            'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        IF NOT v_multi_row THEN
            v_delete_marker_peek_query_strict :=
                'SELECT marker_page.name FROM (' || v_batch_query_strict || ') marker_page LIMIT 1';
        END IF;
    END IF;

    -- ========================================================================
    -- SEEK INITIALIZATION: Determine starting position
    -- ========================================================================
    IF v_start = '' THEN
        IF v_is_asc THEN
            v_next_seek := v_prefix;
        ELSE
            -- DESC without cursor performs one specialized initial seek so
            -- partial current-version and delete-marker indexes remain available.
            EXECUTE format(
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY o.name COLLATE "C" DESC LIMIT 1',
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND o.name COLLATE "C" >= $2 AND o.name COLLATE "C" < $3'
                    ELSE ''
                END,
                v_version_filter
            )
            INTO v_next_seek
            USING _bucket_id, v_prefix, v_upper_bound;

            IF v_next_seek IS NOT NULL THEN
                v_next_seek := v_next_seek || delimiter_param;
            ELSE
                RETURN;
            END IF;
        END IF;
    ELSE
        -- Folder continuation tokens retain their trailing delimiter. A
        -- delimiter-less startAfter is always a literal key boundary.
        v_cursor_is_folder := delimiter_param <> ''
            AND v_start_relative <> ''
            AND right(v_start_relative, length(delimiter_param)) = delimiter_param;

        IF v_cursor_is_folder THEN
            v_next_seek := CASE
                WHEN right(v_start, length(delimiter_param)) = delimiter_param
                    THEN v_start
                ELSE v_start || delimiter_param
            END;
            IF v_is_asc THEN
                v_next_seek := left(v_next_seek, -1)
                    || chr(ascii(right(v_next_seek, 1)) + 1);
            END IF;
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- leaf object: when v_multi_row, stay on v_start with the
            -- caller-supplied tiebreak so a page boundary mid-key resumes
            -- that key's remaining rows instead of skipping them. Truncate
            -- to milliseconds like every other v_next_seek_at assignment -
            -- harmless today since object.ts's cursor always round-trips
            -- through JS Date first, but this shouldn't rely on that.
            IF v_multi_row THEN
                v_next_seek := v_start;
                v_next_seek_at := date_trunc('milliseconds', next_token_archived_at);
                v_next_seek_version := coalesce(next_token_version, '');
                v_next_seek_strict := coalesce(next_token, '') = '';
            ELSIF v_is_asc THEN
                v_next_seek := v_start;
                v_next_seek_strict := true;
            ELSE
                v_next_seek := v_start;
            END IF;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= max_keys;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;

        -- STEP 1: PEEK using STATIC SQL (plan cached, very fast)
        -- v_multi_row is branched here (rather than folded into the WHERE
        -- clause as a bound parameter) so each concrete query keeps an
        -- unconditional seek predicate - once PL/pgSQL switches to its
        -- cached generic plan (after 5 calls), a parameter-gated
        -- "(NOT v_multi_row AND name >= $x) OR (v_multi_row AND ...)"
        -- predicate stops the planner from using name as an index
        -- condition at all, degrading every subsequent peek to a full
        -- index scan filtered row-by-row instead of a bounded range scan.
        -- v_multi_row's seek predicate is a keyset tuple comparison
        -- ("name > x OR (name = x AND tiebreak)") - Postgres does not
        -- split this OR into indexable form even with fully literal
        -- values, so it falls back to a full scan filtered row-by-row.
        -- Splitting it into two independently-indexable branches (exact
        -- name match with the tiebreak filter, vs. strictly-past name)
        -- combined with UNION ALL lets each branch keep name as a real
        -- index condition; the outer ORDER BY/LIMIT picks whichever of
        -- the (at most 2) rows sorts first.
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING _bucket_id, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END,
                    1, v_next_seek_at, v_next_seek_version, v_next_seek_strict;
        ELSIF v_multi_row THEN
            IF v_is_asc THEN
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" < v_upper_bound
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek AND o.name COLLATE "C" < v_upper_bound
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" >= v_prefix
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek AND o.name COLLATE "C" >= v_prefix
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        ELSE
            -- Single-row mode is always noncurrent_versions='exclude'. Keep
            -- this predicate literal so generic plans use the current index.
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.name COLLATE "C" >= v_prefix
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(v_peek_name, v_prefix, delimiter_param);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Emit and skip to next folder (no heap access needed)
            name := v_common_prefix;
            id := NULL;
            updated_at := NULL;
            created_at := NULL;
            last_accessed_at := NULL;
            metadata := NULL;
            version := NULL;
            archived_at := NULL;
            is_delete_marker := NULL;
            is_versioned := NULL;
            RETURN NEXT;
            v_count := v_count + 1;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := left(v_common_prefix, -1)
                    || chr(ascii(right(v_common_prefix, 1)) + 1);
            ELSE
                v_next_seek := v_common_prefix;
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row THEN v_batch_query_strict ELSE v_batch_query END
                USING _bucket_id, v_next_seek,
                CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END, v_file_batch_size, v_next_seek_at, v_next_seek_version,
                v_next_seek_strict
            LOOP
                v_common_prefix := storage.get_common_prefix(v_current.name, v_prefix, delimiter_param);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN v_current.name
                        ELSE v_current.name || delimiter_param
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Emit file
                name := v_current.name;
                id := v_current.id;
                updated_at := v_current.updated_at;
                created_at := v_current.created_at;
                last_accessed_at := v_current.last_accessed_at;
                metadata := v_current.metadata;
                version := v_current.version;
                archived_at := v_current.archived_at;
                is_delete_marker := v_current.is_delete_marker;
                is_versioned := v_current.is_versioned;
                RETURN NEXT;
                v_count := v_count + 1;

                -- when v_multi_row, stay on this name and record its
                -- archived_at as the new tiebreak so remaining rows for the
                -- same key are picked up before moving to the next name
                IF v_multi_row THEN
                    v_next_seek := v_current.name;
                    v_next_seek_at := COALESCE(date_trunc('milliseconds', v_current.archived_at), 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                    v_next_seek_strict := false;
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor
                    -- would skip a real key like `name || '!'` (or any
                    -- character sorting below the delimiter), which sorts
                    -- between `name` and `name || delimiter`. Track the real
                    -- name and mark the next comparison strict instead.
                    v_next_seek := v_current.name;
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := v_current.name;
                END IF;

                EXIT WHEN v_count >= max_keys;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.list_objects_with_delimiter made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: operation(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.operation() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


--
-- Name: protect_active_lifecycle_states(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_active_lifecycle_states() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM storage.bucket_lifecycle_states
        WHERE bucket_id = OLD.id
          AND NOT (
              continuation IS NULL
              OR (continuation @> '{"continuationVersion": 1}' AND continuation #> '{batch,inFlight}' IS NULL)
          )
    ) THEN
        RAISE EXCEPTION 'update or delete on table "buckets" violates foreign key constraint "bucket_lifecycle_states_bucket_id_fkey" on table "bucket_lifecycle_states"'
            USING ERRCODE = 'foreign_key_violation',
                  DETAIL = format('Key (id)=(%s) is still referenced from table "bucket_lifecycle_states".', OLD.id),
                  SCHEMA = 'storage',
                  TABLE = 'bucket_lifecycle_states',
                  CONSTRAINT = 'bucket_lifecycle_states_bucket_id_fkey';
    END IF;
    RETURN OLD;
END;
$$;


--
-- Name: protect_bucket_control_columns(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_bucket_control_columns() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  configuration_changed boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.lifecycle_configuration IS NOT NULL
       OR NEW.lifecycle_configuration_generation IS NOT NULL THEN
      IF NOT pg_has_role(current_user, TG_ARGV[0], 'MEMBER') THEN
        RAISE EXCEPTION 'only members of the configured storage service role may insert lifecycle policy state'
          USING ERRCODE = '42501',
                HINT = format(
                  'Insert with both lifecycle columns NULL and configure lifecycle through the Storage API afterward, or insert as a member of %I.',
                  TG_ARGV[0]
                );
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  configuration_changed =
    OLD.lifecycle_configuration IS DISTINCT FROM NEW.lifecycle_configuration
    OR OLD.lifecycle_configuration_generation IS DISTINCT FROM NEW.lifecycle_configuration_generation;

  IF NOT configuration_changed THEN
    RETURN NEW;
  END IF;

  IF NEW.type IS DISTINCT FROM 'STANDARD' THEN
    RAISE EXCEPTION 'bucket versioning and lifecycle controls require a Standard bucket'
      USING ERRCODE = '0A000';
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     AND NEW.lifecycle_configuration_generation IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     OR NEW.lifecycle_configuration_generation IS NULL
     OR OLD.lifecycle_configuration IS NOT DISTINCT FROM NEW.lifecycle_configuration
     OR OLD.lifecycle_configuration_generation IS NOT DISTINCT FROM NEW.lifecycle_configuration_generation THEN
    RAISE EXCEPTION 'a changed lifecycle policy requires a new non-null generation'
      USING ERRCODE = '22023';
  END IF;

  RETURN NEW;
END;
$$;


--
-- Name: protect_delete(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Check if storage.allow_delete_query is set to 'true'
    IF COALESCE(current_setting('storage.allow_delete_query', true), 'false') != 'true' THEN
        RAISE EXCEPTION 'Direct deletion from storage tables is not allowed. Use the Storage API instead.'
            USING HINT = 'This prevents accidental data loss from orphaned objects.',
                  ERRCODE = '42501';
    END IF;
    RETURN NULL;
END;
$$;


--
-- Name: reconcile_lifecycle_state(text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.reconcile_lifecycle_state(target_bucket_id text, policy_changed boolean) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
    bucket storage.buckets%ROWTYPE;
    active boolean;
    idle boolean;
    state_generation uuid;
BEGIN
    SELECT * INTO bucket FROM storage.buckets WHERE id = target_bucket_id FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    SELECT continuation IS NULL OR (
               continuation @> '{"continuationVersion": 1}'
               AND continuation #> '{batch,inFlight}' IS NULL
           ), generation
    INTO idle, state_generation
    FROM storage.bucket_lifecycle_states
    WHERE bucket_id = target_bucket_id
    FOR UPDATE;

    IF bucket.lifecycle_configuration IS NULL THEN
        DELETE FROM storage.bucket_lifecycle_states
        WHERE bucket_id = target_bucket_id
          AND idle IS TRUE;

        UPDATE storage.bucket_lifecycle_states
        SET next_run_at = clock_timestamp(), updated_at = clock_timestamp()
        WHERE bucket_id = target_bucket_id
          AND idle IS NOT TRUE;
        RETURN;
    END IF;

    active := bucket.versioning_status <> 'DISABLED'
        AND bucket.lifecycle_configuration @> '{"rules":[{"status":"Enabled"}]}'::jsonb;

    -- The state row records the generation it was reconciled with so callers need not detect
    -- policy changes. Rows without a recorded generation keep their work.
    policy_changed := policy_changed OR (
        state_generation IS NOT NULL AND state_generation <> bucket.lifecycle_configuration_generation
    );

    INSERT INTO storage.bucket_lifecycle_states AS state (bucket_id, generation, next_run_at)
    VALUES (bucket.id, bucket.lifecycle_configuration_generation, CASE WHEN active THEN clock_timestamp() END)
    ON CONFLICT (bucket_id) DO UPDATE
    SET next_run_at = CASE
            WHEN policy_changed THEN
                CASE WHEN active OR idle IS NOT TRUE THEN clock_timestamp() END
            ELSE EXCLUDED.next_run_at
        END,
        generation = EXCLUDED.generation,
        claim_id = CASE WHEN policy_changed AND idle IS TRUE
                        THEN NULL ELSE state.claim_id END,
        claim_until = CASE WHEN policy_changed AND idle IS TRUE
                           THEN NULL ELSE state.claim_until END,
        continuation = CASE WHEN policy_changed AND idle IS TRUE
                            THEN NULL ELSE state.continuation END,
        failure_count = CASE WHEN policy_changed AND idle IS TRUE
                             THEN 0 ELSE state.failure_count END,
        last_error = CASE WHEN policy_changed AND idle IS TRUE
                          THEN NULL ELSE state.last_error END,
        updated_at = clock_timestamp()
    WHERE policy_changed OR (state.next_run_at IS NULL AND EXCLUDED.next_run_at IS NOT NULL);
END;
$$;


--
-- Name: search(text, text, integer, integer, integer, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;
    v_delimiter CONSTANT TEXT := '/';

    -- Configuration
    v_limit INT;
    v_prefix TEXT;
    v_prefix_lower TEXT;
    v_prefix_len INT;
    v_prefix_start INT;
    v_combined_levels INT;
    v_is_asc BOOLEAN;
    v_order_by TEXT;
    v_sort_order TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;
    v_multi_row BOOLEAN;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

    -- Seek state
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_count INT := 0;
    v_skipped INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;
    v_previous_skipped INT;
BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_limit := LEAST(coalesce(limits, 100), 1500);
    v_prefix := coalesce(prefix, '') || coalesce(search, '');
    v_prefix_lower := lower(v_prefix);
    v_prefix_len := length(coalesce(prefix, ''));
    v_prefix_start := coalesce(array_length(string_to_array(coalesce(prefix, ''), v_delimiter), 1), 1);
    v_combined_levels := coalesce(array_length(string_to_array(v_prefix, v_delimiter), 1), 1);
    v_is_asc := lower(coalesce(sortorder, 'asc')) = 'asc';
    v_file_batch_size := LEAST(GREATEST(v_limit * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Validate sort column
    CASE lower(coalesce(sortcolumn, 'name'))
        WHEN 'name' THEN v_order_by := 'name';
        WHEN 'updated_at' THEN v_order_by := 'updated_at';
        WHEN 'created_at' THEN v_order_by := 'created_at';
        WHEN 'last_accessed_at' THEN v_order_by := 'last_accessed_at';
        ELSE v_order_by := 'name';
    END CASE;

    v_sort_order := CASE WHEN v_is_asc THEN 'asc' ELSE 'desc' END;

    -- ========================================================================
    -- NON-NAME SORTING: Use path_tokens approach
    -- ========================================================================
    IF v_order_by != 'name' THEN
        RETURN QUERY EXECUTE format(
            $sql$
            WITH folders AS (
                SELECT array_to_string(path_tokens[$1:$2], '/') AS folder
                FROM storage.objects
                WHERE objects.name ILIKE $3 || '%%'
                  AND bucket_id = $4
                  AND array_length(objects.path_tokens, 1) <> $2
                  AND ($7 != 'exclude' OR objects.archived_at IS NULL)
                  AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
                  AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
                  AND ($8 != 'only' OR objects.is_delete_marker)
                GROUP BY folder
                ORDER BY folder %s
            )
            (SELECT folder AS "name",
                   NULL::uuid AS id,
                   NULL::timestamptz AS updated_at,
                   NULL::timestamptz AS created_at,
                   NULL::timestamptz AS last_accessed_at,
                   NULL::jsonb AS metadata,
                   NULL::text AS version,
                   NULL::timestamptz AS archived_at,
                   NULL::boolean AS is_delete_marker,
                   NULL::boolean AS is_versioned FROM folders)
            UNION ALL
            (SELECT array_to_string(path_tokens[$1:$2], '/') AS "name",
                   id, updated_at, created_at, last_accessed_at, metadata,
                   version, archived_at, is_delete_marker, is_versioned
             FROM storage.objects
             WHERE objects.name ILIKE $3 || '%%'
               AND bucket_id = $4
               AND array_length(objects.path_tokens, 1) = $2
               AND ($7 != 'exclude' OR objects.archived_at IS NULL)
               AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
               AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
               AND ($8 != 'only' OR objects.is_delete_marker)
             -- name, then version, as tiebreaks so two versions of the same
             -- key tying on the sort column still sort deterministically
             ORDER BY %I %s, name COLLATE "C" %s, COALESCE(version, '') %s)
            LIMIT $5 OFFSET $6
            $sql$, v_sort_order, v_order_by, v_sort_order, v_sort_order, v_sort_order
        ) USING v_prefix_start, v_combined_levels, v_prefix, bucketname, v_limit, offsets, noncurrent_versions, delete_markers;
        RETURN;
    END IF;

    -- ========================================================================
    -- NAME SORTING: Hybrid skip-scan with batch optimization
    -- ========================================================================

    -- Calculate upper bound for prefix filtering
    IF v_prefix_lower = '' THEN
        v_upper_bound := NULL;
    ELSIF right(v_prefix_lower, 1) = v_delimiter THEN
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(v_delimiter) + 1);
    ELSE
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(right(v_prefix_lower, 1)) + 1);
    END IF;

    -- Build a resume-safe batch query. The exact-name branch returns remaining
    -- versions after the current (archived_at, version) boundary; the strict
    -- name branch returns subsequent keys. UNION ALL keeps both predicates
    -- independently indexable.
    IF v_is_asc THEN
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2 AND lower(o.name) COLLATE "C" < $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    ELSE
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2 AND lower(o.name) COLLATE "C" >= $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    END IF;

    -- Keep the delete-marker predicate literal so the cached generic
    -- plan can use idx_objects_delete_markers during the main-loop peek.
    IF delete_markers = 'only' THEN
        IF v_multi_row THEN
            v_delete_marker_peek_query :=
                'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        ELSIF v_is_asc THEN
            -- Two separate literal query strings, not one gated by a bound
            -- boolean: folding "$n AND op1 OR NOT $n AND op2" into a single
            -- query defeats the generic plan's ability to push either
            -- comparison into the index. Branching in PL/pgSQL control flow
            -- instead keeps each query's index condition intact.
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" >= $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
            -- Strict variant: used once the single-row ASC batch advance
            -- (below) has left v_next_seek pointing at the last row already
            -- emitted, so a plain >= would re-match it forever.
            v_delete_marker_peek_query_strict :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" > $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
        ELSE
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" < $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" >= $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1';
        END IF;
    END IF;

    -- Initialize seek position
    IF v_is_asc THEN
        v_next_seek := v_prefix_lower;
    ELSE
        -- DESC performs one specialized initial seek so partial current-version
        -- and delete-marker indexes remain available.
        EXECUTE format(
            'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1',
            CASE WHEN v_upper_bound IS NOT NULL
                THEN ' AND lower(o.name) COLLATE "C" >= $2 AND lower(o.name) COLLATE "C" < $3'
                ELSE ''
            END,
            v_version_filter
        )
        INTO v_peek_name
        USING bucketname, v_prefix_lower, v_upper_bound;

        IF v_peek_name IS NOT NULL THEN
            v_next_seek := lower(v_peek_name) || v_delimiter;
        ELSE
            RETURN;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch and
    -- the delete-marker-only path
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= v_limit;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;
        v_previous_skipped := v_skipped;

        -- STEP 1: PEEK
        v_peek_name := NULL;
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END,
                    1, v_next_seek_at, v_next_seek_version;
        ELSIF v_multi_row AND v_next_seek_at IS NOT NULL THEN
            SELECT o.name INTO v_peek_name
            FROM storage.objects o
            WHERE o.bucket_id = bucketname
              AND lower(o.name) COLLATE "C" = v_next_seek
              AND (COALESCE(o.archived_at, 'infinity'::timestamptz) < v_next_seek_at
                   OR (COALESCE(o.archived_at, 'infinity'::timestamptz) = v_next_seek_at
                       AND COALESCE(o.version, '') > v_next_seek_version))
              AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
              AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
              AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
              AND (delete_markers != 'only' OR o.is_delete_marker)
            ORDER BY COALESCE(o.archived_at, 'infinity'::timestamptz) DESC,
                     COALESCE(o.version, '') ASC
            LIMIT 1;

            -- The current key is exhausted. Clear its version boundary and
            -- make the following ASC name peek strict. Appending '/' is not a
            -- valid lexical successor because keys ending in characters such
            -- as '!' sort between the exhausted name and name || '/'.
            IF v_peek_name IS NULL THEN
                IF v_is_asc THEN
                    v_next_seek_strict := true;
                END IF;
                v_next_seek_at := NULL;
                v_next_seek_version := '';
            END IF;
        END IF;

        -- Single-row mode is always noncurrent_versions='exclude'. Keep the
        -- current-row predicate literal so generic plans use the current index.
        IF delete_markers != 'only' AND v_peek_name IS NULL AND NOT v_multi_row THEN
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL AND v_is_asc THEN
            IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_next_seek_strict THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL THEN
            IF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- If the peek landed on a different key than we were tracking, any
        -- version boundary belongs to the OLD key and must not leak into the
        -- new one - e.g. the deleteMarkers='only' peek doesn't know or care
        -- whether it's continuing the same key or jumping to a new one, so
        -- it never clears these itself.
        IF lower(v_peek_name) IS DISTINCT FROM v_next_seek THEN
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        END IF;

        -- The peek is authoritative for the next key to process. This is
        -- especially important after exhausting a multi-version key: the
        -- version boundary has been cleared, so executing the batch against
        -- a stale v_next_seek would replay every version of that old key.
        v_next_seek := lower(v_peek_name);
        v_next_seek_strict := false;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(lower(v_peek_name), v_prefix_lower, v_delimiter);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Handle offset, emit if needed, skip to next folder
            IF v_skipped < offsets THEN
                v_skipped := v_skipped + 1;
            ELSE
                name := substring(rtrim(storage.get_common_prefix(v_peek_name, v_prefix, v_delimiter), v_delimiter) from v_prefix_len + 1);
                id := NULL;
                updated_at := NULL;
                created_at := NULL;
                last_accessed_at := NULL;
                metadata := NULL;
                version := NULL;
                archived_at := NULL;
                is_delete_marker := NULL;
                is_versioned := NULL;
                RETURN NEXT;
                v_count := v_count + 1;
            END IF;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := lower(left(v_common_prefix, -1)) || chr(ascii(v_delimiter) + 1);
            ELSE
                v_next_seek := lower(v_common_prefix);
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix_lower is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE v_batch_query
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END, v_file_batch_size,
                    v_next_seek_at, v_next_seek_version
            LOOP
                v_common_prefix := storage.get_common_prefix(lower(v_current.name), v_prefix_lower, v_delimiter);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too - it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN lower(v_current.name)
                        ELSE lower(v_current.name) || v_delimiter
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Handle offset skipping
                IF v_skipped < offsets THEN
                    v_skipped := v_skipped + 1;
                ELSE
                    -- Emit file
                    name := substring(v_current.name from v_prefix_len + 1);
                    id := v_current.id;
                    updated_at := v_current.updated_at;
                    created_at := v_current.created_at;
                    last_accessed_at := v_current.last_accessed_at;
                    metadata := v_current.metadata;
                    version := v_current.version;
                    archived_at := v_current.archived_at;
                    is_delete_marker := v_current.is_delete_marker;
                    is_versioned := v_current.is_versioned;
                    RETURN NEXT;
                    v_count := v_count + 1;
                END IF;

                -- Multi-row mode must remain on this key until all of its
                -- versions have crossed the internal batch boundary.
                IF v_multi_row THEN
                    v_next_seek := lower(v_current.name);
                    v_next_seek_at := COALESCE(v_current.archived_at, 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor would
                    -- skip a real key like `name || '!'` (or any character
                    -- sorting below the delimiter), which sorts between `name`
                    -- and `name || delimiter`. Track the real name and mark the
                    -- next comparison strict instead - same fix as the
                    -- exhausted-key case above.
                    v_next_seek := lower(v_current.name);
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := lower(v_current.name);
                END IF;

                EXIT WHEN v_count >= v_limit;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_skipped = v_previous_skipped
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.search made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: search_by_timestamp(text, text, integer, integer, text, text, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_by_timestamp(p_prefix text, p_bucket_id text, p_limit integer, p_level integer, p_start_after text, p_sort_order text, p_sort_column text, p_sort_column_after text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, p_start_after_version text DEFAULT ''::text) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_cursor_op text;
    v_query text;
    v_prefix text;
    v_prefix_pattern text;
    v_sort_order text;
    v_sort_column text;
    v_version_tiebreak text;
BEGIN
    v_prefix := coalesce(p_prefix, '');
    -- Keep the raw prefix for common-prefix calculations and escape only LIKE metacharacters.
    v_prefix_pattern := replace(v_prefix, chr(92), chr(92) || chr(92));
    v_prefix_pattern := replace(v_prefix_pattern, '%', chr(92) || '%');
    v_prefix_pattern := replace(v_prefix_pattern, '_', chr(92) || '_');

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    -- $9 is only populated in multi-row mode; it's always '' otherwise, so
    -- only use each row's real version as a tiebreak in multi-row mode.
    v_version_tiebreak := CASE WHEN noncurrent_versions IN ('only', 'include') THEN 'COALESCE(version, '''')' ELSE '''''' END;

    -- Defense-in-depth: this function is independently reachable and must
    -- not trust p_sort_order/p_sort_column to already be validated by a
    -- caller. Normalize to the same strict allow-list storage.search_v2
    -- uses before interpolating anything into dynamic SQL below.
    v_sort_order := lower(coalesce(p_sort_order, 'asc'));
    IF v_sort_order NOT IN ('asc', 'desc') THEN
        v_sort_order := 'asc';
    END IF;

    v_sort_column := lower(coalesce(p_sort_column, 'updated_at'));
    IF v_sort_column NOT IN ('updated_at', 'created_at') THEN
        v_sort_column := 'updated_at';
    END IF;

    IF v_sort_order = 'asc' THEN
        v_cursor_op := '>';
    ELSE
        v_cursor_op := '<';
    END IF;

    v_query := format($sql$
        WITH raw_objects AS (
            SELECT
                o.name AS obj_name,
                o.id AS obj_id,
                o.updated_at AS obj_updated_at,
                o.created_at AS obj_created_at,
                o.last_accessed_at AS obj_last_accessed_at,
                o.metadata AS obj_metadata,
                o.version AS obj_version,
                o.archived_at AS obj_archived_at,
                o.is_delete_marker AS obj_is_delete_marker,
                o.is_versioned AS obj_is_versioned,
                storage.get_common_prefix(o.name, $1, '/') AS common_prefix
            FROM storage.objects o
            WHERE o.bucket_id = $2
              AND o.name COLLATE "C" LIKE $10 || '%%'
              AND ($7 != 'exclude' OR o.archived_at IS NULL)
              AND ($7 != 'only' OR o.archived_at IS NOT NULL)
              AND ($8 != 'exclude' OR NOT o.is_delete_marker)
              AND ($8 != 'only' OR o.is_delete_marker)
        ),
        -- Aggregate common prefixes (folders)
        -- Both created_at and updated_at use MIN(obj_created_at) to match the old prefixes table behavior
        aggregated_prefixes AS (
            SELECT
                common_prefix AS name,
                NULL::uuid AS id,
                MIN(obj_created_at) AS updated_at,
                MIN(obj_created_at) AS created_at,
                NULL::timestamptz AS last_accessed_at,
                NULL::jsonb AS metadata,
                NULL::text AS version,
                NULL::timestamptz AS archived_at,
                NULL::boolean AS is_delete_marker,
                NULL::boolean AS is_versioned,
                TRUE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NOT NULL
            GROUP BY common_prefix
        ),
        leaf_objects AS (
            SELECT
                obj_name AS name,
                obj_id AS id,
                obj_updated_at AS updated_at,
                obj_created_at AS created_at,
                obj_last_accessed_at AS last_accessed_at,
                obj_metadata AS metadata,
                obj_version AS version,
                obj_archived_at AS archived_at,
                obj_is_delete_marker AS is_delete_marker,
                obj_is_versioned AS is_versioned,
                FALSE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NULL
        ),
        combined AS (
            SELECT * FROM aggregated_prefixes
            UNION ALL
            SELECT * FROM leaf_objects
        ),
        filtered AS (
            SELECT *
            FROM combined
            WHERE (
                $5 = ''
                OR ROW(
                    COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz),
                    name COLLATE "C",
                    %s
                ) %s ROW(
                    -- truncated the same way as the stored value above
                    date_trunc('milliseconds', COALESCE(NULLIF($6, '')::timestamptz, 'epoch'::timestamptz)),
                    $5,
                    $9
                )
            )
        )
        SELECT
            split_part(name, '/', $3) AS key,
            name,
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata,
            version,
            archived_at,
            is_delete_marker,
            is_versioned
        FROM filtered
        ORDER BY
            COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz) %s,
            name COLLATE "C" %s,
            COALESCE(version, '') %s
        LIMIT $4
    $sql$,
        v_sort_column,
        v_version_tiebreak,
        v_cursor_op,
        v_sort_column,
        v_sort_order,
        v_sort_order,
        v_sort_order
    );

    -- version is the third tiebreak component for two versions of the same
    -- key tying on both timestamp and name (see filtered CTE / ORDER BY above)
    RETURN QUERY EXECUTE v_query
    USING v_prefix, p_bucket_id, p_level, p_limit, p_start_after, p_sort_column_after, noncurrent_versions, delete_markers, coalesce(p_start_after_version, ''), v_prefix_pattern;
END;
$_$;


--
-- Name: search_v2(text, text, integer, integer, text, text, text, text, text, text, timestamp with time zone, text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v2(prefix text, bucket_name text, limits integer DEFAULT 100, levels integer DEFAULT 1, start_after text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, sort_column text DEFAULT 'name'::text, sort_column_after text DEFAULT ''::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, start_after_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, start_after_version text DEFAULT ''::text, start_after_is_continuation boolean DEFAULT false) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_sort_col text;
    v_sort_ord text;
    v_limit int;
BEGIN
    -- Cap limit to maximum of 1500 records
    v_limit := LEAST(coalesce(limits, 100), 1500);

    -- Validate and normalize sort_order
    v_sort_ord := lower(coalesce(sort_order, 'asc'));
    IF v_sort_ord NOT IN ('asc', 'desc') THEN
        v_sort_ord := 'asc';
    END IF;

    -- Validate and normalize sort_column
    v_sort_col := lower(coalesce(sort_column, 'name'));
    IF v_sort_col NOT IN ('name', 'updated_at', 'created_at') THEN
        v_sort_col := 'name';
    END IF;

    -- Route to appropriate implementation
    IF v_sort_col = 'name' THEN
        -- Use list_objects_with_delimiter for name sorting (most efficient: O(k * log n))
        RETURN QUERY
        SELECT
            split_part(l.name, '/', levels) AS key,
            l.name AS name,
            l.id,
            l.updated_at,
            l.created_at,
            l.last_accessed_at,
            l.metadata,
            l.version,
            l.archived_at,
            l.is_delete_marker,
            l.is_versioned
        FROM storage.list_objects_with_delimiter(
            bucket_name,
            coalesce(prefix, ''),
            '/',
            v_limit,
            CASE WHEN start_after_is_continuation THEN '' ELSE start_after END,
            CASE WHEN start_after_is_continuation THEN start_after ELSE '' END,
            v_sort_ord,
            noncurrent_versions,
            delete_markers,
            start_after_archived_at,
            start_after_version
        ) l;
    ELSE
        -- Use aggregation approach for timestamp sorting
        -- Not efficient for large datasets but supports correct pagination
        RETURN QUERY SELECT * FROM storage.search_by_timestamp(
            prefix, bucket_name, v_limit, levels, start_after,
            v_sort_ord, v_sort_col, sort_column_after,
            noncurrent_versions, delete_markers, start_after_version
        );
    END IF;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW; 
END;
$$;


--
-- Name: wake_lifecycle_state(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.wake_lifecycle_state() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.lifecycle_configuration IS NULL THEN
        RETURN NEW;
    END IF;

    PERFORM storage.reconcile_lifecycle_state(NEW.id, false);
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_log_entries; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.audit_log_entries (
    instance_id uuid,
    id uuid NOT NULL,
    payload json,
    created_at timestamp with time zone,
    ip_address character varying(64) DEFAULT ''::character varying NOT NULL
);


--
-- Name: TABLE audit_log_entries; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.audit_log_entries IS 'Auth: Audit trail for user actions.';


--
-- Name: custom_oauth_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.custom_oauth_providers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    provider_type text NOT NULL,
    identifier text NOT NULL,
    name text NOT NULL,
    client_id text NOT NULL,
    client_secret text NOT NULL,
    acceptable_client_ids text[] DEFAULT '{}'::text[] NOT NULL,
    scopes text[] DEFAULT '{}'::text[] NOT NULL,
    pkce_enabled boolean DEFAULT true NOT NULL,
    attribute_mapping jsonb DEFAULT '{}'::jsonb NOT NULL,
    authorization_params jsonb DEFAULT '{}'::jsonb NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    email_optional boolean DEFAULT false NOT NULL,
    issuer text,
    discovery_url text,
    skip_nonce_check boolean DEFAULT false NOT NULL,
    cached_discovery jsonb,
    discovery_cached_at timestamp with time zone,
    authorization_url text,
    token_url text,
    userinfo_url text,
    jwks_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    custom_claims_allowlist text[] DEFAULT '{}'::text[] NOT NULL,
    client_auth_method text DEFAULT 'client_secret'::text NOT NULL,
    client_assertion_audience text,
    CONSTRAINT custom_oauth_providers_authorization_url_https CHECK (((authorization_url IS NULL) OR (authorization_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_authorization_url_length CHECK (((authorization_url IS NULL) OR (char_length(authorization_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_client_id_length CHECK (((char_length(client_id) >= 1) AND (char_length(client_id) <= 512))),
    CONSTRAINT custom_oauth_providers_discovery_url_length CHECK (((discovery_url IS NULL) OR (char_length(discovery_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_identifier_format CHECK ((identifier ~ '^[a-z0-9][a-z0-9:-]{0,48}[a-z0-9]$'::text)),
    CONSTRAINT custom_oauth_providers_issuer_length CHECK (((issuer IS NULL) OR ((char_length(issuer) >= 1) AND (char_length(issuer) <= 2048)))),
    CONSTRAINT custom_oauth_providers_jwks_uri_https CHECK (((jwks_uri IS NULL) OR (jwks_uri ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_jwks_uri_length CHECK (((jwks_uri IS NULL) OR (char_length(jwks_uri) <= 2048))),
    CONSTRAINT custom_oauth_providers_name_length CHECK (((char_length(name) >= 1) AND (char_length(name) <= 100))),
    CONSTRAINT custom_oauth_providers_oauth2_requires_endpoints CHECK (((provider_type <> 'oauth2'::text) OR ((authorization_url IS NOT NULL) AND (token_url IS NOT NULL) AND (userinfo_url IS NOT NULL)))),
    CONSTRAINT custom_oauth_providers_oidc_discovery_url_https CHECK (((provider_type <> 'oidc'::text) OR (discovery_url IS NULL) OR (discovery_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_issuer_https CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NULL) OR (issuer ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_requires_issuer CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NOT NULL))),
    CONSTRAINT custom_oauth_providers_provider_type_check CHECK ((provider_type = ANY (ARRAY['oauth2'::text, 'oidc'::text]))),
    CONSTRAINT custom_oauth_providers_token_url_https CHECK (((token_url IS NULL) OR (token_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_token_url_length CHECK (((token_url IS NULL) OR (char_length(token_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_userinfo_url_https CHECK (((userinfo_url IS NULL) OR (userinfo_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_userinfo_url_length CHECK (((userinfo_url IS NULL) OR (char_length(userinfo_url) <= 2048)))
);


--
-- Name: flow_state; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.flow_state (
    id uuid NOT NULL,
    user_id uuid,
    auth_code text,
    code_challenge_method auth.code_challenge_method,
    code_challenge text,
    provider_type text NOT NULL,
    provider_access_token text,
    provider_refresh_token text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    authentication_method text NOT NULL,
    auth_code_issued_at timestamp with time zone,
    invite_token text,
    referrer text,
    oauth_client_state_id uuid,
    linking_target_id uuid,
    email_optional boolean DEFAULT false NOT NULL
);


--
-- Name: TABLE flow_state; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.flow_state IS 'Stores metadata for all OAuth/SSO login flows';


--
-- Name: identities; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.identities (
    provider_id text NOT NULL,
    user_id uuid NOT NULL,
    identity_data jsonb NOT NULL,
    provider text NOT NULL,
    last_sign_in_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    email text GENERATED ALWAYS AS (lower((identity_data ->> 'email'::text))) STORED,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: TABLE identities; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.identities IS 'Auth: Stores identities associated to a user.';


--
-- Name: COLUMN identities.email; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.identities.email IS 'Auth: Email is a generated column that references the optional email property in the identity_data';


--
-- Name: instances; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.instances (
    id uuid NOT NULL,
    uuid uuid,
    raw_base_config text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: TABLE instances; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.instances IS 'Auth: Manages users across multiple sites.';


--
-- Name: mfa_amr_claims; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_amr_claims (
    session_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    authentication_method text NOT NULL,
    id uuid NOT NULL
);


--
-- Name: TABLE mfa_amr_claims; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_amr_claims IS 'auth: stores authenticator method reference claims for multi factor authentication';


--
-- Name: mfa_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_challenges (
    id uuid NOT NULL,
    factor_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    verified_at timestamp with time zone,
    ip_address inet NOT NULL,
    otp_code text,
    web_authn_session_data jsonb
);


--
-- Name: TABLE mfa_challenges; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_challenges IS 'auth: stores metadata about challenge requests made';


--
-- Name: mfa_factors; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_factors (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    friendly_name text,
    factor_type auth.factor_type NOT NULL,
    status auth.factor_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    secret text,
    phone text,
    last_challenged_at timestamp with time zone,
    web_authn_credential jsonb,
    web_authn_aaguid uuid,
    last_webauthn_challenge_data jsonb
);


--
-- Name: TABLE mfa_factors; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_factors IS 'auth: stores metadata about factors';


--
-- Name: COLUMN mfa_factors.last_webauthn_challenge_data; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.mfa_factors.last_webauthn_challenge_data IS 'Stores the latest WebAuthn challenge data including attestation/assertion for customer verification';


--
-- Name: mfa_recovery_code_sets; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_code_sets (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    mfa_factor_id uuid NOT NULL,
    failed_verification_count integer DEFAULT 0 NOT NULL,
    verification_locked_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT mfa_recovery_code_sets_failed_verification_count_check CHECK ((failed_verification_count >= 0))
);


--
-- Name: mfa_recovery_codes; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_codes (
    id uuid NOT NULL,
    mfa_recovery_code_set_id uuid NOT NULL,
    code_hash text NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: oauth_authorizations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_authorizations (
    id uuid NOT NULL,
    authorization_id text NOT NULL,
    client_id uuid NOT NULL,
    user_id uuid,
    redirect_uri text NOT NULL,
    scope text NOT NULL,
    state text,
    resource text,
    code_challenge text,
    code_challenge_method auth.code_challenge_method,
    response_type auth.oauth_response_type DEFAULT 'code'::auth.oauth_response_type NOT NULL,
    status auth.oauth_authorization_status DEFAULT 'pending'::auth.oauth_authorization_status NOT NULL,
    authorization_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:03:00'::interval) NOT NULL,
    approved_at timestamp with time zone,
    nonce text,
    CONSTRAINT oauth_authorizations_authorization_code_length CHECK ((char_length(authorization_code) <= 255)),
    CONSTRAINT oauth_authorizations_code_challenge_length CHECK ((char_length(code_challenge) <= 128)),
    CONSTRAINT oauth_authorizations_expires_at_future CHECK ((expires_at > created_at)),
    CONSTRAINT oauth_authorizations_nonce_length CHECK ((char_length(nonce) <= 255)),
    CONSTRAINT oauth_authorizations_redirect_uri_length CHECK ((char_length(redirect_uri) <= 2048)),
    CONSTRAINT oauth_authorizations_resource_length CHECK ((char_length(resource) <= 2048)),
    CONSTRAINT oauth_authorizations_scope_length CHECK ((char_length(scope) <= 4096)),
    CONSTRAINT oauth_authorizations_state_length CHECK ((char_length(state) <= 4096))
);


--
-- Name: oauth_client_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_client_states (
    id uuid NOT NULL,
    provider_type text NOT NULL,
    code_verifier text,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: TABLE oauth_client_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.oauth_client_states IS 'Stores OAuth states for third-party provider authentication flows where Supabase acts as the OAuth client.';


--
-- Name: oauth_clients; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_clients (
    id uuid NOT NULL,
    client_secret_hash text,
    registration_type auth.oauth_registration_type NOT NULL,
    redirect_uris text NOT NULL,
    grant_types text NOT NULL,
    client_name text,
    client_uri text,
    logo_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    client_type auth.oauth_client_type DEFAULT 'confidential'::auth.oauth_client_type NOT NULL,
    token_endpoint_auth_method text NOT NULL,
    CONSTRAINT oauth_clients_client_name_length CHECK ((char_length(client_name) <= 1024)),
    CONSTRAINT oauth_clients_client_uri_length CHECK ((char_length(client_uri) <= 2048)),
    CONSTRAINT oauth_clients_logo_uri_length CHECK ((char_length(logo_uri) <= 2048)),
    CONSTRAINT oauth_clients_token_endpoint_auth_method_check CHECK ((token_endpoint_auth_method = ANY (ARRAY['client_secret_basic'::text, 'client_secret_post'::text, 'none'::text])))
);


--
-- Name: oauth_consents; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_consents (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    client_id uuid NOT NULL,
    scopes text NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    CONSTRAINT oauth_consents_revoked_after_granted CHECK (((revoked_at IS NULL) OR (revoked_at >= granted_at))),
    CONSTRAINT oauth_consents_scopes_length CHECK ((char_length(scopes) <= 2048)),
    CONSTRAINT oauth_consents_scopes_not_empty CHECK ((char_length(TRIM(BOTH FROM scopes)) > 0))
);


--
-- Name: one_time_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.one_time_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_type auth.one_time_token_type NOT NULL,
    token_hash text NOT NULL,
    relates_to text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    link_token_hash text,
    CONSTRAINT one_time_tokens_token_hash_check CHECK ((char_length(token_hash) > 0))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.refresh_tokens (
    instance_id uuid,
    id bigint NOT NULL,
    token character varying(255),
    user_id character varying(255),
    revoked boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    parent character varying(255),
    session_id uuid
);


--
-- Name: TABLE refresh_tokens; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.refresh_tokens IS 'Auth: Store of tokens used to refresh JWT tokens once they expire.';


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: auth; Owner: -
--

CREATE SEQUENCE auth.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: -
--

ALTER SEQUENCE auth.refresh_tokens_id_seq OWNED BY auth.refresh_tokens.id;


--
-- Name: saml_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_providers (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    entity_id text NOT NULL,
    metadata_xml text NOT NULL,
    metadata_url text,
    attribute_mapping jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    name_id_format text,
    dedicated_scope boolean,
    CONSTRAINT "entity_id not empty" CHECK ((char_length(entity_id) > 0)),
    CONSTRAINT "metadata_url not empty" CHECK (((metadata_url = NULL::text) OR (char_length(metadata_url) > 0))),
    CONSTRAINT "metadata_xml not empty" CHECK ((char_length(metadata_xml) > 0))
);


--
-- Name: TABLE saml_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_providers IS 'Auth: Manages SAML Identity Provider connections.';


--
-- Name: saml_relay_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_relay_states (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    request_id text NOT NULL,
    for_email text,
    redirect_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    flow_state_id uuid,
    CONSTRAINT "request_id not empty" CHECK ((char_length(request_id) > 0))
);


--
-- Name: TABLE saml_relay_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_relay_states IS 'Auth: Contains SAML Relay State information for each Service Provider initiated login.';


--
-- Name: schema_migrations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.schema_migrations (
    version character varying(255) NOT NULL
);


--
-- Name: TABLE schema_migrations; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.schema_migrations IS 'Auth: Manages updates to the auth system.';


--
-- Name: scim_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_tokens (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    token_hash text NOT NULL,
    prefix text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    revoked_at timestamp with time zone,
    last_used_at timestamp with time zone,
    CONSTRAINT scim_tokens_expires_at_future CHECK (((expires_at IS NULL) OR (expires_at > created_at))),
    CONSTRAINT scim_tokens_revoked_after_created CHECK (((revoked_at IS NULL) OR (revoked_at >= created_at))),
    CONSTRAINT scim_tokens_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: scim_users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_users (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    user_id uuid,
    resource jsonb NOT NULL,
    user_name text GENERATED ALWAYS AS (lower((resource ->> 'userName'::text))) STORED NOT NULL,
    external_id text GENERATED ALWAYS AS ((resource ->> 'externalId'::text)) STORED,
    active boolean GENERATED ALWAYS AS (COALESCE(((resource ->> 'active'::text))::boolean, true)) STORED NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: sessions; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sessions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    factor_id uuid,
    aal auth.aal_level,
    not_after timestamp with time zone,
    refreshed_at timestamp without time zone,
    user_agent text,
    ip inet,
    tag text,
    oauth_client_id uuid,
    refresh_token_hmac_key text,
    refresh_token_counter bigint,
    scopes text,
    CONSTRAINT sessions_scopes_length CHECK ((char_length(scopes) <= 4096))
);


--
-- Name: TABLE sessions; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sessions IS 'Auth: Stores session data associated to a user.';


--
-- Name: COLUMN sessions.not_after; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.not_after IS 'Auth: Not after is a nullable column that contains a timestamp after which the session should be regarded as expired.';


--
-- Name: COLUMN sessions.refresh_token_hmac_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_hmac_key IS 'Holds a HMAC-SHA256 key used to sign refresh tokens for this session.';


--
-- Name: COLUMN sessions.refresh_token_counter; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_counter IS 'Holds the ID (counter) of the last issued refresh token.';


--
-- Name: sso_domains; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_domains (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    domain text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "domain not empty" CHECK ((char_length(domain) > 0))
);


--
-- Name: TABLE sso_domains; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_domains IS 'Auth: Manages SSO email address domain mapping to an SSO Identity Provider.';


--
-- Name: sso_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_providers (
    id uuid NOT NULL,
    resource_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    disabled boolean,
    CONSTRAINT "resource_id not empty" CHECK (((resource_id = NULL::text) OR (char_length(resource_id) > 0)))
);


--
-- Name: TABLE sso_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_providers IS 'Auth: Manages SSO identity provider information; see saml_providers for SAML.';


--
-- Name: COLUMN sso_providers.resource_id; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sso_providers.resource_id IS 'Auth: Uniquely identifies a SSO provider according to a user-chosen resource ID (case insensitive), useful in infrastructure as code.';


--
-- Name: users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.users (
    instance_id uuid,
    id uuid NOT NULL,
    aud character varying(255),
    role character varying(255),
    email character varying(255),
    encrypted_password character varying(255),
    email_confirmed_at timestamp with time zone,
    invited_at timestamp with time zone,
    confirmation_token character varying(255),
    confirmation_sent_at timestamp with time zone,
    recovery_token character varying(255),
    recovery_sent_at timestamp with time zone,
    email_change_token_new character varying(255),
    email_change character varying(255),
    email_change_sent_at timestamp with time zone,
    last_sign_in_at timestamp with time zone,
    raw_app_meta_data jsonb,
    raw_user_meta_data jsonb,
    is_super_admin boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    phone text DEFAULT NULL::character varying,
    phone_confirmed_at timestamp with time zone,
    phone_change text DEFAULT ''::character varying,
    phone_change_token character varying(255) DEFAULT ''::character varying,
    phone_change_sent_at timestamp with time zone,
    confirmed_at timestamp with time zone GENERATED ALWAYS AS (LEAST(email_confirmed_at, phone_confirmed_at)) STORED,
    email_change_token_current character varying(255) DEFAULT ''::character varying,
    email_change_confirm_status smallint DEFAULT 0,
    banned_until timestamp with time zone,
    reauthentication_token character varying(255) DEFAULT ''::character varying,
    reauthentication_sent_at timestamp with time zone,
    is_sso_user boolean DEFAULT false NOT NULL,
    deleted_at timestamp with time zone,
    is_anonymous boolean DEFAULT false NOT NULL,
    CONSTRAINT users_email_change_confirm_status_check CHECK (((email_change_confirm_status >= 0) AND (email_change_confirm_status <= 2)))
);


--
-- Name: TABLE users; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.users IS 'Auth: Stores user login data within a secure schema.';


--
-- Name: COLUMN users.is_sso_user; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.users.is_sso_user IS 'Auth: Set this column to true when the account comes from SSO. These accounts can have duplicate emails.';


--
-- Name: webauthn_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_challenges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    challenge_type text NOT NULL,
    session_data jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    CONSTRAINT webauthn_challenges_challenge_type_check CHECK ((challenge_type = ANY (ARRAY['signup'::text, 'registration'::text, 'authentication'::text])))
);


--
-- Name: webauthn_credentials; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_credentials (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    credential_id bytea NOT NULL,
    public_key bytea NOT NULL,
    attestation_type text DEFAULT ''::text NOT NULL,
    aaguid uuid,
    sign_count bigint DEFAULT 0 NOT NULL,
    transports jsonb DEFAULT '[]'::jsonb NOT NULL,
    backup_eligible boolean DEFAULT false NOT NULL,
    backed_up boolean DEFAULT false NOT NULL,
    friendly_name text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    last_used_at timestamp with time zone
);


--
-- Name: categorias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.categorias (
    codigo integer NOT NULL,
    nome text NOT NULL
);


--
-- Name: centros_distribuicao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.centros_distribuicao (
    codigo text NOT NULL,
    nome text NOT NULL,
    estado text NOT NULL
);


--
-- Name: colaboradores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.colaboradores (
    matricula text NOT NULL,
    nome text NOT NULL,
    funcao text,
    cod_filial integer NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    data_desligamento date,
    criado_por text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_por text,
    atualizado_em timestamp with time zone
);


--
-- Name: configuracoes_sistema; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.configuracoes_sistema (
    chave text NOT NULL,
    valor text NOT NULL,
    descricao text NOT NULL,
    atualizado_por text,
    atualizado_em timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: emprestimos_ferramenta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.emprestimos_ferramenta (
    numero text NOT NULL,
    cod_ferramenta text NOT NULL,
    descricao_ferramenta text,
    tipo_controle text NOT NULL,
    quantidade double precision DEFAULT 1 NOT NULL,
    tecnico text NOT NULL,
    data_emprestimo timestamp with time zone DEFAULT now() NOT NULL,
    data_prevista_devolucao date,
    data_devolucao_real timestamp with time zone,
    registrado_por text,
    observacao text
);


--
-- Name: enderecos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.enderecos (
    id bigint NOT NULL,
    cod_cd text NOT NULL,
    rua character(1) NOT NULL,
    predio smallint NOT NULL,
    nivel smallint NOT NULL,
    apartamento smallint NOT NULL,
    codigo text GENERATED ALWAYS AS ((((((((rua)::text || '.'::text) || lpad((predio)::text, 2, '0'::text)) || '.'::text) || lpad((nivel)::text, 2, '0'::text)) || '.'::text) || lpad((apartamento)::text, 2, '0'::text))) STORED,
    ativo boolean DEFAULT true NOT NULL,
    criado_por text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT enderecos_apartamento_check CHECK (((apartamento >= 1) AND (apartamento <= 99))),
    CONSTRAINT enderecos_nivel_check CHECK (((nivel >= 1) AND (nivel <= 99))),
    CONSTRAINT enderecos_predio_check CHECK (((predio >= 1) AND (predio <= 99))),
    CONSTRAINT enderecos_rua_check CHECK ((rua ~ '^[A-Z]$'::text))
);


--
-- Name: enderecos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.enderecos ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.enderecos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: entradas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.entradas (
    id integer NOT NULL,
    numero_documento text NOT NULL,
    data text NOT NULL,
    cod_filial integer,
    filial text,
    cod_fornecedor text,
    fornecedor text,
    cod_material text NOT NULL,
    descricao text,
    quantidade double precision NOT NULL,
    valor_unitario double precision DEFAULT 0,
    valor_total double precision DEFAULT 0,
    registrado_por text DEFAULT ''::text,
    cod_cd text DEFAULT 'MG'::text,
    valor_total_nf numeric(14,2) DEFAULT 0,
    numero_solicitacao text,
    data_lancamento date,
    tipo_entrada text DEFAULT 'COM_NF'::text NOT NULL,
    motivo_categoria text,
    justificativa_detalhe text,
    CONSTRAINT chk_entradas_tipo_entrada CHECK ((tipo_entrada = ANY (ARRAY['COM_NF'::text, 'SEM_NF'::text])))
);


--
-- Name: entradas_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.entradas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: entradas_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.entradas_id_seq OWNED BY public.entradas.id;


--
-- Name: estoque_cd; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.estoque_cd (
    cod_material text NOT NULL,
    cod_cd text NOT NULL,
    estoque double precision DEFAULT 0 NOT NULL,
    estoque_minimo double precision DEFAULT 0 NOT NULL,
    estoque_maximo double precision DEFAULT 0 NOT NULL,
    status_mix text DEFAULT 'ATIVO'::text NOT NULL,
    CONSTRAINT estoque_cd_status_mix_check CHECK ((status_mix = ANY (ARRAY['ATIVO'::text, 'SOB_DEMANDA'::text, 'INATIVO'::text])))
);


--
-- Name: ferramentas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ferramentas (
    codigo text NOT NULL,
    descricao text NOT NULL,
    tipo_controle text,
    estoque double precision DEFAULT 0 NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    cod_tipo text,
    tipo text,
    custo_reposicao numeric(12,2),
    custo_medio numeric(14,4),
    controla_patrimonio boolean DEFAULT false NOT NULL,
    CONSTRAINT ck_ferramentas_custo_reposicao CHECK (((custo_reposicao IS NULL) OR (custo_reposicao >= (0)::numeric))),
    CONSTRAINT ck_ferramentas_estoque_nao_negativo CHECK ((estoque >= (0)::double precision)),
    CONSTRAINT ferramentas_tipo_controle_check CHECK ((tipo_controle = ANY (ARRAY['INVENTARIO_TECNICO'::text, 'ESTOQUE'::text])))
);


--
-- Name: filiais; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.filiais (
    codigo integer NOT NULL,
    nome text NOT NULL,
    estado text NOT NULL
);


--
-- Name: fornecedores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fornecedores (
    codigo text NOT NULL,
    razao_social text NOT NULL,
    cnpj_cpf text NOT NULL,
    inscricao_estadual text
);


--
-- Name: historico_acessos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historico_acessos (
    id integer NOT NULL,
    usuario text NOT NULL,
    data text NOT NULL,
    hora text NOT NULL,
    versao text
);


--
-- Name: historico_acessos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.historico_acessos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: historico_acessos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.historico_acessos_id_seq OWNED BY public.historico_acessos.id;


--
-- Name: historico_status_compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historico_status_compra (
    id bigint NOT NULL,
    numero text NOT NULL,
    item integer,
    status_anterior text,
    status_novo text NOT NULL,
    usuario text NOT NULL,
    data_hora timestamp with time zone DEFAULT now(),
    observacao text,
    fornecedor text,
    previsao_entrega text
);


--
-- Name: historico_status_compra_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.historico_status_compra_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: historico_status_compra_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.historico_status_compra_id_seq OWNED BY public.historico_status_compra.id;


--
-- Name: historico_status_separacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.historico_status_separacao (
    id bigint NOT NULL,
    numero text NOT NULL,
    status_anterior text,
    status_novo text,
    usuario text,
    data_hora timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: historico_status_separacao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.historico_status_separacao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: historico_status_separacao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.historico_status_separacao_id_seq OWNED BY public.historico_status_separacao.id;


--
-- Name: inventario_eventos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventario_eventos (
    id bigint NOT NULL,
    inventario_id integer NOT NULL,
    item_id integer,
    evento text NOT NULL,
    usuario text NOT NULL,
    detalhe text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: inventario_eventos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inventario_eventos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inventario_eventos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inventario_eventos_id_seq OWNED BY public.inventario_eventos.id;


--
-- Name: inventario_itens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventario_itens (
    id integer NOT NULL,
    inventario_id integer NOT NULL,
    cod_material text NOT NULL,
    descricao text,
    enderecos text,
    status text DEFAULT 'PENDENTE'::text NOT NULL,
    qtd_contada numeric,
    saldo_contagem numeric,
    contado_por text,
    contado_em timestamp with time zone,
    recontagem_responsavel text,
    qtd_recontada numeric,
    saldo_recontagem numeric,
    recontado_por text,
    recontado_em timestamp with time zone,
    ajuste numeric,
    decidido_por text,
    decidido_em timestamp with time zone,
    justificativa text,
    CONSTRAINT inventario_itens_status_check CHECK ((status = ANY (ARRAY['PENDENTE'::text, 'OK'::text, 'DIVERGENTE'::text, 'RECONTAGEM'::text, 'AJUSTADO'::text, 'IGNORADO'::text])))
);


--
-- Name: inventario_itens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inventario_itens_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inventario_itens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inventario_itens_id_seq OWNED BY public.inventario_itens.id;


--
-- Name: inventarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inventarios (
    id integer NOT NULL,
    cod_cd text NOT NULL,
    titulo text NOT NULL,
    tipo text NOT NULL,
    status text DEFAULT 'ABERTO'::text NOT NULL,
    responsavel text NOT NULL,
    criado_por text NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    prazo date NOT NULL,
    tolerancia_pct numeric DEFAULT 0 NOT NULL,
    tolerancia_abs numeric DEFAULT 0 NOT NULL,
    concluido_em timestamp with time zone,
    concluido_por text,
    acuracia numeric,
    observacao text,
    CONSTRAINT inventarios_status_check CHECK ((status = ANY (ARRAY['ABERTO'::text, 'EM_REVISAO'::text, 'CONCLUIDO'::text, 'CANCELADO'::text]))),
    CONSTRAINT inventarios_tipo_check CHECK ((tipo = ANY (ARRAY['ENDERECO'::text, 'SELECIONADO'::text, 'ALEATORIO'::text]))),
    CONSTRAINT inventarios_tolerancia_abs_check CHECK ((tolerancia_abs >= (0)::numeric)),
    CONSTRAINT inventarios_tolerancia_pct_check CHECK ((tolerancia_pct >= (0)::numeric))
);


--
-- Name: inventarios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inventarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inventarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inventarios_id_seq OWNED BY public.inventarios.id;


--
-- Name: itens_solicitacao_separacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.itens_solicitacao_separacao (
    numero text NOT NULL,
    item integer NOT NULL,
    cod_material text NOT NULL,
    descricao text,
    cod_unidade text,
    unidade text,
    quantidade_solicitada double precision NOT NULL,
    quantidade_separada double precision DEFAULT 0 NOT NULL
);


--
-- Name: kits_ferramenta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kits_ferramenta (
    id bigint NOT NULL,
    nome text NOT NULL,
    funcao_sugerida text,
    ativo boolean DEFAULT true NOT NULL,
    criado_por text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    atualizado_por text,
    atualizado_em timestamp with time zone
);


--
-- Name: kits_ferramenta_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.kits_ferramenta ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.kits_ferramenta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: kits_ferramenta_itens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kits_ferramenta_itens (
    id_kit bigint NOT NULL,
    cod_ferramenta text NOT NULL,
    quantidade numeric(12,3) NOT NULL,
    CONSTRAINT kits_ferramenta_itens_quantidade_check CHECK ((quantidade > (0)::numeric))
);


--
-- Name: localizacoes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.localizacoes (
    codigo text NOT NULL,
    descricao text NOT NULL,
    lado character(1),
    CONSTRAINT localizacoes_lado_check CHECK (((lado IS NULL) OR (lado = ANY (ARRAY['E'::bpchar, 'D'::bpchar]))))
);


--
-- Name: log_alertas_compras; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_alertas_compras (
    id bigint NOT NULL,
    usuario text NOT NULL,
    tipo text NOT NULL,
    numeros text DEFAULT ''::text NOT NULL,
    acao text NOT NULL,
    data_hora timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: log_alertas_compras_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_alertas_compras_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_alertas_compras_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_alertas_compras_id_seq OWNED BY public.log_alertas_compras.id;


--
-- Name: log_alteracoes_estoque; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_alteracoes_estoque (
    id bigint NOT NULL,
    data_hora timestamp with time zone DEFAULT now() NOT NULL,
    cod_material text NOT NULL,
    descricao text,
    tipo text,
    quantidade numeric,
    estoque_antes numeric,
    estoque_depois numeric,
    usuario text,
    filial text,
    observacao text
);


--
-- Name: log_alteracoes_estoque_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_alteracoes_estoque_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_alteracoes_estoque_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_alteracoes_estoque_id_seq OWNED BY public.log_alteracoes_estoque.id;


--
-- Name: log_alteracoes_quantidade_sc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_alteracoes_quantidade_sc (
    id integer NOT NULL,
    sc_numero text NOT NULL,
    sc_item integer NOT NULL,
    cod_material text,
    descricao_material text,
    quantidade_anterior numeric(15,4) NOT NULL,
    quantidade_nova numeric(15,4) NOT NULL,
    justificativa text NOT NULL,
    alterado_por text NOT NULL,
    data_alteracao timestamp with time zone DEFAULT now()
);


--
-- Name: TABLE log_alteracoes_quantidade_sc; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.log_alteracoes_quantidade_sc IS 'Auditoria de alterações de quantidade de itens de Solicitação de Compra.
     Cada linha registra quem alterou, de qual valor para qual valor e com qual justificativa.';


--
-- Name: log_alteracoes_quantidade_sc_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_alteracoes_quantidade_sc_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_alteracoes_quantidade_sc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_alteracoes_quantidade_sc_id_seq OWNED BY public.log_alteracoes_quantidade_sc.id;


--
-- Name: log_estornos_entrada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_estornos_entrada (
    id bigint NOT NULL,
    entrada_id integer NOT NULL,
    dados_item jsonb NOT NULL,
    estornado_em timestamp with time zone DEFAULT now()
);


--
-- Name: log_estornos_entrada_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_estornos_entrada_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_estornos_entrada_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_estornos_entrada_id_seq OWNED BY public.log_estornos_entrada.id;


--
-- Name: log_exclusoes_item_sc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_exclusoes_item_sc (
    id integer NOT NULL,
    sc_numero text NOT NULL,
    sc_item integer NOT NULL,
    cod_material text,
    descricao_material text,
    quantidade numeric(15,4),
    status_no_momento text NOT NULL,
    justificativa text NOT NULL,
    excluido_por text NOT NULL,
    data_exclusao timestamp with time zone DEFAULT now()
);


--
-- Name: log_exclusoes_item_sc_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_exclusoes_item_sc_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_exclusoes_item_sc_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_exclusoes_item_sc_id_seq OWNED BY public.log_exclusoes_item_sc.id;


--
-- Name: materiais; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.materiais (
    codigo text NOT NULL,
    descricao text NOT NULL,
    cod_categoria integer,
    categoria text,
    aplicacao text,
    cod_unidade text,
    unidade text,
    cod_localizacao text,
    localizacao text,
    estoque double precision DEFAULT 0,
    estoque_minimo double precision DEFAULT 0,
    indicador double precision DEFAULT 0,
    estoque_maximo double precision DEFAULT 0,
    classificacao text DEFAULT 'D'::text,
    cod_subconjunto integer
);


--
-- Name: materiais_abaixo_minimo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.materiais_abaixo_minimo AS
 SELECT codigo,
    descricao,
    cod_categoria,
    categoria,
    aplicacao,
    cod_unidade,
    unidade,
    cod_localizacao,
    localizacao,
    estoque,
    estoque_minimo,
    indicador
   FROM public.materiais
  WHERE ((estoque < estoque_minimo) AND (estoque_minimo > (0)::double precision));


--
-- Name: material_endereco; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.material_endereco (
    cod_material text NOT NULL,
    cod_cd text NOT NULL,
    endereco_id bigint NOT NULL,
    criado_por text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: movimentos_ferramentaria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.movimentos_ferramentaria (
    id bigint NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    chave_idempotencia uuid,
    tipo text NOT NULL,
    cod_ferramenta text NOT NULL,
    quantidade numeric(12,3) NOT NULL,
    custo_unitario numeric(12,2),
    saldo_apos numeric(12,3) NOT NULL,
    patrimonio text,
    termo_numero bigint,
    documento text,
    observacao text,
    usuario text NOT NULL,
    CONSTRAINT movimentos_ferramentaria_tipo_check CHECK ((tipo = ANY (ARRAY['ENTRADA'::text, 'AJUSTE'::text, 'SAIDA_TERMO'::text, 'DEVOLUCAO'::text, 'BAIXA'::text, 'ESTORNO'::text])))
);


--
-- Name: movimentos_ferramentaria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.movimentos_ferramentaria_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: movimentos_ferramentaria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.movimentos_ferramentaria_id_seq OWNED BY public.movimentos_ferramentaria.id;


--
-- Name: patrimonios_ferramenta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.patrimonios_ferramenta (
    numero text NOT NULL,
    cod_ferramenta text NOT NULL,
    custo_aquisicao numeric(12,2),
    situacao text DEFAULT 'FERRAMENTARIA'::text NOT NULL,
    criado_por text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT patrimonios_ferramenta_situacao_check CHECK ((situacao = ANY (ARRAY['FERRAMENTARIA'::text, 'EM_POSSE'::text, 'DANIFICADA'::text, 'PERDIDA'::text, 'BAIXADA'::text])))
);


--
-- Name: posse_ferramenta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.posse_ferramenta (
    id bigint NOT NULL,
    termo_origem bigint NOT NULL,
    termo_baixa bigint,
    matricula text NOT NULL,
    cod_ferramenta text NOT NULL,
    descricao_ferramenta text,
    patrimonio text,
    quantidade numeric(12,3) NOT NULL,
    qtd_devolvida numeric(12,3) DEFAULT 0 NOT NULL,
    custo_unitario numeric(12,2),
    condicao_entrega text DEFAULT 'NOVA'::text NOT NULL,
    modo text NOT NULL,
    data_prevista_devolucao date,
    situacao text DEFAULT 'EM_POSSE'::text NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT posse_ferramenta_check CHECK ((qtd_devolvida <= quantidade)),
    CONSTRAINT posse_ferramenta_condicao_entrega_check CHECK ((condicao_entrega = ANY (ARRAY['NOVA'::text, 'USADA_BOA'::text]))),
    CONSTRAINT posse_ferramenta_modo_check CHECK ((modo = ANY (ARRAY['ENTREGA'::text, 'EMPRESTIMO'::text]))),
    CONSTRAINT posse_ferramenta_qtd_devolvida_check CHECK ((qtd_devolvida >= (0)::numeric)),
    CONSTRAINT posse_ferramenta_quantidade_check CHECK ((quantidade > (0)::numeric)),
    CONSTRAINT posse_ferramenta_situacao_check CHECK ((situacao = ANY (ARRAY['EM_POSSE'::text, 'DEVOLVIDA'::text, 'DANIFICADA'::text, 'PERDIDA'::text])))
);


--
-- Name: posse_ferramenta_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.posse_ferramenta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: posse_ferramenta_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.posse_ferramenta_id_seq OWNED BY public.posse_ferramenta.id;


--
-- Name: saidas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.saidas (
    numero text NOT NULL,
    data text NOT NULL,
    solicitante text,
    cod_filial integer,
    filial text,
    item integer NOT NULL,
    cod_material text NOT NULL,
    descricao text,
    cod_unidade text,
    unidade text,
    quantidade double precision NOT NULL,
    atividade text,
    registrado_por text DEFAULT ''::text,
    cod_cd text DEFAULT 'MG'::text,
    numero_chamado text,
    assunto_chamado text,
    descricao_chamado text,
    motivo_sem_chamado text
);


--
-- Name: saidas_resumo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.saidas_resumo AS
 SELECT DISTINCT numero,
    data,
    solicitante,
    cod_filial,
    filial
   FROM public.saidas;


--
-- Name: seq_termo_ferramenta; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.seq_termo_ferramenta
    START WITH 70000001
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: solicitacoes_compra; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitacoes_compra (
    numero text NOT NULL,
    ordem_servico text,
    data text NOT NULL,
    solicitante text,
    cod_filial integer,
    filial text,
    item integer NOT NULL,
    cod_material text NOT NULL,
    descricao text,
    cod_unidade text,
    unidade text,
    quantidade double precision NOT NULL,
    atividade text,
    status text,
    fornecedor text,
    previsao_entrega text,
    criticidade text DEFAULT 'NORMAL'::text,
    comprador text,
    observacao text DEFAULT ''::text,
    nota_fiscal text DEFAULT ''::text,
    valor_unitario_orcado numeric(14,2),
    valor_total_orcado numeric(14,2),
    comprador_designado text DEFAULT ''::text,
    suprir_estoque boolean DEFAULT false,
    cd_destino text
);


--
-- Name: COLUMN solicitacoes_compra.valor_unitario_orcado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.solicitacoes_compra.valor_unitario_orcado IS 'Valor unitário orçado pelo comprador — obrigatório ao avançar para Aprovação Gerencial';


--
-- Name: COLUMN solicitacoes_compra.valor_total_orcado; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.solicitacoes_compra.valor_total_orcado IS 'Valor total orçado = quantidade × valor_unitario_orcado — calculado automaticamente pelo sistema';


--
-- Name: sla_compradores; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.sla_compradores AS
 SELECT h2.usuario AS comprador,
    sc.numero,
    sc.criticidade,
    min(
        CASE
            WHEN (h2.status_novo = 'PENDENTE'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END) AS data_pendente,
    min(
        CASE
            WHEN (h2.status_novo = 'EM ORÇAMENTO'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END) AS data_orcamento,
    min(
        CASE
            WHEN (h2.status_novo = 'COMPRA REALIZADA'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END) AS data_compra,
    min(
        CASE
            WHEN (h2.status_novo = 'MATERIAL ENTREGUE'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END) AS data_entrega,
    (EXTRACT(epoch FROM (min(
        CASE
            WHEN (h2.status_novo = 'COMPRA REALIZADA'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END) - min(
        CASE
            WHEN (h2.status_novo = 'PENDENTE'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END))) / 86400.0) AS dias_ate_compra,
    (EXTRACT(epoch FROM (min(
        CASE
            WHEN (h2.status_novo = 'MATERIAL ENTREGUE'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END) - min(
        CASE
            WHEN (h2.status_novo = 'COMPRA REALIZADA'::text) THEN h2.data_hora
            ELSE NULL::timestamp with time zone
        END))) / 86400.0) AS dias_ate_entrega
   FROM (public.historico_status_compra h2
     JOIN ( SELECT DISTINCT solicitacoes_compra.numero,
            solicitacoes_compra.criticidade
           FROM public.solicitacoes_compra) sc ON ((sc.numero = h2.numero)))
  GROUP BY h2.usuario, sc.numero, sc.criticidade;


--
-- Name: solicitacoes_cadastro; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitacoes_cadastro (
    codigo text NOT NULL,
    descricao text NOT NULL,
    cod_categoria integer,
    categoria text,
    aplicacao text,
    status text DEFAULT 'PENDENTE'::text,
    cod_unidade text,
    unidade text,
    solicitado_por text DEFAULT ''::text,
    aprovado_por text DEFAULT ''::text,
    data_aprovacao timestamp with time zone,
    cod_material_criado text,
    estoque_minimo double precision DEFAULT 0,
    estoque_maximo double precision DEFAULT 0,
    impacto_operacional text,
    necessidade_estoque text,
    prazo_reposicao text,
    frequencia_uso text,
    qtd_minima_sugerida numeric DEFAULT 0,
    qtd_maxima_sugerida numeric DEFAULT 0,
    classificacao_sugerida text,
    motivo_classificacao text,
    classificacao_aprovador text,
    justificativa_classificacao text
);


--
-- Name: solicitacoes_compra_resumo; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.solicitacoes_compra_resumo AS
 WITH prioridade_status AS (
         SELECT solicitacoes_compra.numero,
            solicitacoes_compra.status,
                CASE solicitacoes_compra.status
                    WHEN 'PENDENTE'::text THEN 1
                    WHEN 'EM ORÇAMENTO'::text THEN 2
                    WHEN 'APROVAÇÃO GERENCIAL'::text THEN 3
                    WHEN 'APROVAÇÃO DIRETORIA'::text THEN 4
                    WHEN 'COMPRA REALIZADA'::text THEN 5
                    WHEN 'AGUARDANDO COLETA'::text THEN 6
                    WHEN 'MATERIAL ENTREGUE'::text THEN 7
                    WHEN 'PAUSADA PELA GERENCIA'::text THEN 8
                    WHEN 'PAUSADA PELA DIRETORIA'::text THEN 9
                    WHEN 'CANCELADA SUPERVISÃO'::text THEN 10
                    WHEN 'CANCELADA GERENCIA'::text THEN 11
                    WHEN 'CANCELADA DIRETORIA'::text THEN 12
                    ELSE 99
                END AS prioridade
           FROM public.solicitacoes_compra
        ), status_sc AS (
         SELECT DISTINCT ON (prioridade_status.numero) prioridade_status.numero,
            prioridade_status.status AS status_calculado
           FROM prioridade_status
          ORDER BY prioridade_status.numero, prioridade_status.prioridade
        ), compradores_sc AS (
         SELECT solicitacoes_compra.numero,
            string_agg(DISTINCT solicitacoes_compra.comprador, '/'::text ORDER BY solicitacoes_compra.comprador) AS compradores_lista
           FROM public.solicitacoes_compra
          WHERE ((solicitacoes_compra.comprador IS NOT NULL) AND (solicitacoes_compra.comprador <> ''::text))
          GROUP BY solicitacoes_compra.numero
        ), designado_sc AS (
         SELECT solicitacoes_compra.numero,
            max(solicitacoes_compra.comprador_designado) AS comprador_designado
           FROM public.solicitacoes_compra
          GROUP BY solicitacoes_compra.numero
        ), dados_cabecalho AS (
         SELECT DISTINCT ON (solicitacoes_compra.numero) solicitacoes_compra.numero,
            solicitacoes_compra.ordem_servico,
            solicitacoes_compra.data,
            solicitacoes_compra.solicitante,
            solicitacoes_compra.cod_filial,
            solicitacoes_compra.filial,
            solicitacoes_compra.criticidade,
            solicitacoes_compra.atividade
           FROM public.solicitacoes_compra
          ORDER BY solicitacoes_compra.numero, solicitacoes_compra.item
        )
 SELECT dc.numero,
    dc.ordem_servico,
    dc.data,
    dc.solicitante,
    dc.cod_filial,
    dc.filial,
    dc.criticidade,
    ss.status_calculado AS status,
    COALESCE(cs.compradores_lista, ''::text) AS comprador,
    COALESCE(ds.comprador_designado, ''::text) AS comprador_designado,
    dc.atividade
   FROM (((dados_cabecalho dc
     JOIN status_sc ss ON ((ss.numero = dc.numero)))
     LEFT JOIN compradores_sc cs ON ((cs.numero = dc.numero)))
     LEFT JOIN designado_sc ds ON ((ds.numero = dc.numero)));


--
-- Name: solicitacoes_correcao_entrada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitacoes_correcao_entrada (
    id integer NOT NULL,
    numero_documento text NOT NULL,
    tipo text NOT NULL,
    motivo text NOT NULL,
    cod_material text,
    descricao_material text,
    quantidade_atual numeric,
    quantidade_nova numeric,
    status text DEFAULT 'pendente'::text NOT NULL,
    solicitado_por text NOT NULL,
    data_solicitacao timestamp with time zone DEFAULT now(),
    aprovado_por text,
    data_aprovacao timestamp with time zone,
    motivo_rejeicao text,
    cod_fornecedor text,
    CONSTRAINT solicitacoes_correcao_entrada_status_check CHECK ((status = ANY (ARRAY['pendente'::text, 'aprovado'::text, 'rejeitado'::text]))),
    CONSTRAINT solicitacoes_correcao_entrada_tipo_check CHECK ((tipo = ANY (ARRAY['cancelamento'::text, 'ajuste_quantidade'::text])))
);


--
-- Name: solicitacoes_correcao_entrada_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.solicitacoes_correcao_entrada_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: solicitacoes_correcao_entrada_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.solicitacoes_correcao_entrada_id_seq OWNED BY public.solicitacoes_correcao_entrada.id;


--
-- Name: solicitacoes_separacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitacoes_separacao (
    numero text NOT NULL,
    data_solicitacao timestamp with time zone DEFAULT now() NOT NULL,
    solicitante text NOT NULL,
    cod_filial integer NOT NULL,
    filial text NOT NULL,
    cod_cd text NOT NULL,
    atividade text,
    status text DEFAULT 'PENDENTE'::text NOT NULL,
    responsavel text,
    observacao text,
    numero_saida_gerado text,
    atualizado_em timestamp with time zone DEFAULT now() NOT NULL,
    numero_chamado text,
    assunto_chamado text,
    descricao_chamado text
);


--
-- Name: subconjuntos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subconjuntos (
    codigo integer NOT NULL,
    cod_categoria integer NOT NULL,
    nome text NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: termos_ferramenta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.termos_ferramenta (
    numero bigint DEFAULT nextval('public.seq_termo_ferramenta'::regclass) NOT NULL,
    chave_idempotencia uuid,
    tipo text NOT NULL,
    matricula text NOT NULL,
    nome_colaborador text NOT NULL,
    funcao text,
    cod_filial integer,
    nome_filial text,
    data_prevista_devolucao date,
    carga_inicial boolean DEFAULT false NOT NULL,
    status text DEFAULT 'EMITIDO'::text NOT NULL,
    observacao text,
    registrado_por text NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    assinado_em timestamp with time zone,
    assinatura_registrada_por text,
    chave_correcao uuid,
    correcoes integer DEFAULT 0 NOT NULL,
    corrigido_em timestamp with time zone,
    corrigido_por text,
    id_kit bigint,
    nome_kit text,
    lote uuid,
    CONSTRAINT termos_ferramenta_status_check CHECK ((status = ANY (ARRAY['EMITIDO'::text, 'ASSINADO'::text, 'CANCELADO'::text]))),
    CONSTRAINT termos_ferramenta_tipo_check CHECK ((tipo = ANY (ARRAY['ENTREGA'::text, 'EMPRESTIMO'::text, 'DEVOLUCAO'::text, 'TRANSFERENCIA'::text, 'CIENCIA_DESCONTO'::text])))
);


--
-- Name: tipos_ferramenta; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipos_ferramenta (
    codigo text NOT NULL,
    nome text NOT NULL
);


--
-- Name: tipos_localizacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tipos_localizacao (
    codigo text NOT NULL,
    nome text NOT NULL
);


--
-- Name: transacoes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transacoes (
    codigo text NOT NULL,
    descricao text NOT NULL
);


--
-- Name: transferencias_cd; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transferencias_cd (
    id bigint NOT NULL,
    data text NOT NULL,
    cod_material text NOT NULL,
    descricao text DEFAULT ''::text NOT NULL,
    quantidade double precision NOT NULL,
    cd_origem text NOT NULL,
    cd_destino text NOT NULL,
    observacao text DEFAULT ''::text,
    registrado_por text DEFAULT ''::text,
    created_at timestamp with time zone DEFAULT now()
);


--
-- Name: transferencias_cd_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.transferencias_cd_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: transferencias_cd_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.transferencias_cd_id_seq OWNED BY public.transferencias_cd.id;


--
-- Name: unidades_medida; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.unidades_medida (
    codigo text NOT NULL,
    nome text NOT NULL
);


--
-- Name: usuario_papeis; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_papeis (
    id integer NOT NULL,
    usuario_id integer NOT NULL,
    papel text NOT NULL,
    cod_cd text,
    criado_por text,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT usuario_papeis_papel_check CHECK ((papel = ANY (ARRAY['ESTOQUISTA'::text, 'SUPERVISOR'::text, 'GERENTE'::text, 'ANALISTA DE PLANEJAMENTO'::text, 'COMPRADOR'::text, 'LIDER DE COMPRAS'::text])))
);


--
-- Name: usuario_papeis_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuario_papeis_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuario_papeis_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuario_papeis_id_seq OWNED BY public.usuario_papeis.id;


--
-- Name: usuario_transacoes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario_transacoes (
    usuario_id integer NOT NULL,
    transacao_codigo text NOT NULL
);


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    id integer NOT NULL,
    nome text NOT NULL,
    senha text NOT NULL
);


--
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuarios_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuarios_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuarios_id_seq OWNED BY public.usuarios.id;


--
-- Name: messages; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    inserted_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    binary_payload bytea,
    skip_broadcast boolean DEFAULT false NOT NULL,
    expires_at timestamp without time zone
)
PARTITION BY RANGE (inserted_at);


--
-- Name: schema_migrations; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone
);


--
-- Name: subscription; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.subscription (
    id bigint NOT NULL,
    subscription_id uuid NOT NULL,
    entity regclass NOT NULL,
    filters realtime.user_defined_filter[] DEFAULT '{}'::realtime.user_defined_filter[] NOT NULL,
    claims jsonb NOT NULL,
    claims_role regrole GENERATED ALWAYS AS (realtime.to_regrole((claims ->> 'role'::text))) STORED NOT NULL,
    created_at timestamp without time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    action_filter text DEFAULT '*'::text,
    selected_columns text[],
    CONSTRAINT subscription_action_filter_check CHECK ((action_filter = ANY (ARRAY['*'::text, 'INSERT'::text, 'UPDATE'::text, 'DELETE'::text])))
);


--
-- Name: subscription_id_seq; Type: SEQUENCE; Schema: realtime; Owner: -
--

ALTER TABLE realtime.subscription ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME realtime.subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: bucket_lifecycle_states; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.bucket_lifecycle_states (
    bucket_id text NOT NULL,
    generation uuid,
    next_run_at timestamp with time zone,
    claim_id uuid,
    claim_until timestamp with time zone,
    continuation jsonb,
    last_started_at timestamp with time zone,
    last_completed_at timestamp with time zone,
    last_success_at timestamp with time zone,
    last_result jsonb,
    failure_count integer DEFAULT 0 NOT NULL,
    last_error jsonb,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bucket_lifecycle_continuation_object_check CHECK (((continuation IS NULL) OR (jsonb_typeof(continuation) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_failure_count_check CHECK ((failure_count >= 0)),
    CONSTRAINT bucket_lifecycle_last_result_object_check CHECK (((last_result IS NULL) OR (jsonb_typeof(last_result) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_recovery_due_check CHECK (((next_run_at IS NOT NULL) OR (NOT jsonb_path_exists(COALESCE(continuation, '{}'::jsonb), '$."batch"."inFlight"'::jsonpath))))
);


--
-- Name: buckets; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets (
    id text NOT NULL,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text,
    type storage.buckettype DEFAULT 'STANDARD'::storage.buckettype NOT NULL,
    versioning_status text DEFAULT 'DISABLED'::text NOT NULL,
    lifecycle_configuration jsonb,
    lifecycle_configuration_generation uuid,
    CONSTRAINT buckets_lifecycle_configuration_pair_check CHECK (((lifecycle_configuration IS NULL) = (lifecycle_configuration_generation IS NULL))),
    CONSTRAINT buckets_lifecycle_configuration_shape_check CHECK (((lifecycle_configuration IS NULL) OR ((jsonb_typeof(lifecycle_configuration) = 'object'::text) AND (lifecycle_configuration ? 'rules'::text) AND
CASE
    WHEN (jsonb_typeof((lifecycle_configuration -> 'rules'::text)) = 'array'::text) THEN ((jsonb_array_length((lifecycle_configuration -> 'rules'::text)) >= 1) AND (jsonb_array_length((lifecycle_configuration -> 'rules'::text)) <= 1000))
    ELSE false
END))),
    CONSTRAINT buckets_lifecycle_configuration_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR ((lifecycle_configuration IS NULL) AND (lifecycle_configuration_generation IS NULL)))),
    CONSTRAINT buckets_versioning_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR (versioning_status = 'DISABLED'::text))),
    CONSTRAINT buckets_versioning_status_check CHECK ((versioning_status = ANY (ARRAY['DISABLED'::text, 'ENABLED'::text, 'SUSPENDED'::text])))
);


--
-- Name: COLUMN buckets.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.buckets.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: buckets_analytics; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_analytics (
    name text NOT NULL,
    type storage.buckettype DEFAULT 'ANALYTICS'::storage.buckettype NOT NULL,
    format text DEFAULT 'ICEBERG'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: buckets_vectors; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_vectors (
    id text NOT NULL,
    type storage.buckettype DEFAULT 'VECTOR'::storage.buckettype NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: lifecycle_abandoned_artifacts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.lifecycle_abandoned_artifacts (
    bucket_id text NOT NULL,
    key text NOT NULL,
    name text NOT NULL,
    version text,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: migrations; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.migrations (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    hash character varying(40) NOT NULL,
    executed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: objects; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.objects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/'::text)) STORED,
    version text,
    owner_id text,
    user_metadata jsonb,
    archived_at timestamp with time zone,
    is_delete_marker boolean DEFAULT false NOT NULL,
    is_versioned boolean DEFAULT false NOT NULL
);


--
-- Name: COLUMN objects.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.objects.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: s3_multipart_uploads; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads (
    id text NOT NULL,
    in_progress_size bigint DEFAULT 0 NOT NULL,
    upload_signature text NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    version text NOT NULL,
    owner_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_metadata jsonb,
    metadata jsonb
);


--
-- Name: s3_multipart_uploads_parts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    upload_id text NOT NULL,
    size bigint DEFAULT 0 NOT NULL,
    part_number integer NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    etag text NOT NULL,
    owner_id text,
    version text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: vector_indexes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.vector_indexes (
    id text DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    bucket_id text NOT NULL,
    data_type text NOT NULL,
    dimension integer NOT NULL,
    distance_metric text NOT NULL,
    metadata_configuration jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('auth.refresh_tokens_id_seq'::regclass);


--
-- Name: entradas id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entradas ALTER COLUMN id SET DEFAULT nextval('public.entradas_id_seq'::regclass);


--
-- Name: historico_acessos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_acessos ALTER COLUMN id SET DEFAULT nextval('public.historico_acessos_id_seq'::regclass);


--
-- Name: historico_status_compra id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_compra ALTER COLUMN id SET DEFAULT nextval('public.historico_status_compra_id_seq'::regclass);


--
-- Name: historico_status_separacao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_separacao ALTER COLUMN id SET DEFAULT nextval('public.historico_status_separacao_id_seq'::regclass);


--
-- Name: inventario_eventos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario_eventos ALTER COLUMN id SET DEFAULT nextval('public.inventario_eventos_id_seq'::regclass);


--
-- Name: inventario_itens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario_itens ALTER COLUMN id SET DEFAULT nextval('public.inventario_itens_id_seq'::regclass);


--
-- Name: inventarios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventarios ALTER COLUMN id SET DEFAULT nextval('public.inventarios_id_seq'::regclass);


--
-- Name: log_alertas_compras id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_alertas_compras ALTER COLUMN id SET DEFAULT nextval('public.log_alertas_compras_id_seq'::regclass);


--
-- Name: log_alteracoes_estoque id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_alteracoes_estoque ALTER COLUMN id SET DEFAULT nextval('public.log_alteracoes_estoque_id_seq'::regclass);


--
-- Name: log_alteracoes_quantidade_sc id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_alteracoes_quantidade_sc ALTER COLUMN id SET DEFAULT nextval('public.log_alteracoes_quantidade_sc_id_seq'::regclass);


--
-- Name: log_estornos_entrada id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_estornos_entrada ALTER COLUMN id SET DEFAULT nextval('public.log_estornos_entrada_id_seq'::regclass);


--
-- Name: log_exclusoes_item_sc id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_exclusoes_item_sc ALTER COLUMN id SET DEFAULT nextval('public.log_exclusoes_item_sc_id_seq'::regclass);


--
-- Name: movimentos_ferramentaria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentos_ferramentaria ALTER COLUMN id SET DEFAULT nextval('public.movimentos_ferramentaria_id_seq'::regclass);


--
-- Name: posse_ferramenta id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta ALTER COLUMN id SET DEFAULT nextval('public.posse_ferramenta_id_seq'::regclass);


--
-- Name: solicitacoes_correcao_entrada id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacoes_correcao_entrada ALTER COLUMN id SET DEFAULT nextval('public.solicitacoes_correcao_entrada_id_seq'::regclass);


--
-- Name: transferencias_cd id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferencias_cd ALTER COLUMN id SET DEFAULT nextval('public.transferencias_cd_id_seq'::regclass);


--
-- Name: usuario_papeis id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_papeis ALTER COLUMN id SET DEFAULT nextval('public.usuario_papeis_id_seq'::regclass);


--
-- Name: usuarios id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id SET DEFAULT nextval('public.usuarios_id_seq'::regclass);


--
-- Name: mfa_amr_claims amr_id_pk; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT amr_id_pk PRIMARY KEY (id);


--
-- Name: audit_log_entries audit_log_entries_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.audit_log_entries
    ADD CONSTRAINT audit_log_entries_pkey PRIMARY KEY (id);


--
-- Name: custom_oauth_providers custom_oauth_providers_identifier_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_identifier_key UNIQUE (identifier);


--
-- Name: custom_oauth_providers custom_oauth_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_pkey PRIMARY KEY (id);


--
-- Name: flow_state flow_state_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.flow_state
    ADD CONSTRAINT flow_state_pkey PRIMARY KEY (id);


--
-- Name: identities identities_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_pkey PRIMARY KEY (id);


--
-- Name: identities identities_provider_id_provider_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_provider_id_provider_unique UNIQUE (provider_id, provider);


--
-- Name: instances instances_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.instances
    ADD CONSTRAINT instances_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_authentication_method_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_authentication_method_pkey UNIQUE (session_id, authentication_method);


--
-- Name: mfa_challenges mfa_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_pkey PRIMARY KEY (id);


--
-- Name: mfa_factors mfa_factors_last_challenged_at_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_last_challenged_at_key UNIQUE (last_challenged_at);


--
-- Name: mfa_factors mfa_factors_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_key UNIQUE (mfa_factor_id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_key UNIQUE (user_id);


--
-- Name: mfa_recovery_codes mfa_recovery_codes_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_pkey PRIMARY KEY (id);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_code_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_code_key UNIQUE (authorization_code);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_id_key UNIQUE (authorization_id);


--
-- Name: oauth_authorizations oauth_authorizations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_pkey PRIMARY KEY (id);


--
-- Name: oauth_client_states oauth_client_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_client_states
    ADD CONSTRAINT oauth_client_states_pkey PRIMARY KEY (id);


--
-- Name: oauth_clients oauth_clients_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_clients
    ADD CONSTRAINT oauth_clients_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_user_client_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_client_unique UNIQUE (user_id, client_id);


--
-- Name: one_time_tokens one_time_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);


--
-- Name: saml_providers saml_providers_entity_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);


--
-- Name: saml_providers saml_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);


--
-- Name: saml_relay_states saml_relay_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: scim_tokens scim_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_pkey PRIMARY KEY (id);


--
-- Name: scim_users scim_users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: sso_domains sso_domains_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);


--
-- Name: sso_providers sso_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_providers
    ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: webauthn_challenges webauthn_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_pkey PRIMARY KEY (id);


--
-- Name: webauthn_credentials webauthn_credentials_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_pkey PRIMARY KEY (id);


--
-- Name: categorias categorias_nome_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias
    ADD CONSTRAINT categorias_nome_unique UNIQUE (nome);


--
-- Name: categorias categorias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.categorias
    ADD CONSTRAINT categorias_pkey PRIMARY KEY (codigo);


--
-- Name: centros_distribuicao centros_distribuicao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.centros_distribuicao
    ADD CONSTRAINT centros_distribuicao_pkey PRIMARY KEY (codigo);


--
-- Name: colaboradores colaboradores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.colaboradores
    ADD CONSTRAINT colaboradores_pkey PRIMARY KEY (matricula);


--
-- Name: configuracoes_sistema configuracoes_sistema_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.configuracoes_sistema
    ADD CONSTRAINT configuracoes_sistema_pkey PRIMARY KEY (chave);


--
-- Name: emprestimos_ferramenta emprestimos_ferramenta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.emprestimos_ferramenta
    ADD CONSTRAINT emprestimos_ferramenta_pkey PRIMARY KEY (numero);


--
-- Name: enderecos enderecos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enderecos
    ADD CONSTRAINT enderecos_pkey PRIMARY KEY (id);


--
-- Name: entradas entradas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entradas
    ADD CONSTRAINT entradas_pkey PRIMARY KEY (id);


--
-- Name: estoque_cd estoque_cd_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.estoque_cd
    ADD CONSTRAINT estoque_cd_pkey PRIMARY KEY (cod_material, cod_cd);


--
-- Name: ferramentas ferramentas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ferramentas
    ADD CONSTRAINT ferramentas_pkey PRIMARY KEY (codigo);


--
-- Name: filiais filiais_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.filiais
    ADD CONSTRAINT filiais_pkey PRIMARY KEY (codigo);


--
-- Name: fornecedores fornecedores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fornecedores
    ADD CONSTRAINT fornecedores_pkey PRIMARY KEY (codigo);


--
-- Name: historico_acessos historico_acessos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_acessos
    ADD CONSTRAINT historico_acessos_pkey PRIMARY KEY (id);


--
-- Name: historico_status_compra historico_status_compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_compra
    ADD CONSTRAINT historico_status_compra_pkey PRIMARY KEY (id);


--
-- Name: historico_status_separacao historico_status_separacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.historico_status_separacao
    ADD CONSTRAINT historico_status_separacao_pkey PRIMARY KEY (id);


--
-- Name: inventario_eventos inventario_eventos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario_eventos
    ADD CONSTRAINT inventario_eventos_pkey PRIMARY KEY (id);


--
-- Name: inventario_itens inventario_itens_inventario_id_cod_material_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario_itens
    ADD CONSTRAINT inventario_itens_inventario_id_cod_material_key UNIQUE (inventario_id, cod_material);


--
-- Name: inventario_itens inventario_itens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario_itens
    ADD CONSTRAINT inventario_itens_pkey PRIMARY KEY (id);


--
-- Name: inventarios inventarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventarios
    ADD CONSTRAINT inventarios_pkey PRIMARY KEY (id);


--
-- Name: itens_solicitacao_separacao itens_solicitacao_separacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itens_solicitacao_separacao
    ADD CONSTRAINT itens_solicitacao_separacao_pkey PRIMARY KEY (numero, item);


--
-- Name: kits_ferramenta_itens kits_ferramenta_itens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kits_ferramenta_itens
    ADD CONSTRAINT kits_ferramenta_itens_pkey PRIMARY KEY (id_kit, cod_ferramenta);


--
-- Name: kits_ferramenta kits_ferramenta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kits_ferramenta
    ADD CONSTRAINT kits_ferramenta_pkey PRIMARY KEY (id);


--
-- Name: localizacoes localizacoes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.localizacoes
    ADD CONSTRAINT localizacoes_pkey PRIMARY KEY (codigo);


--
-- Name: log_alertas_compras log_alertas_compras_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_alertas_compras
    ADD CONSTRAINT log_alertas_compras_pkey PRIMARY KEY (id);


--
-- Name: log_alteracoes_estoque log_alteracoes_estoque_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_alteracoes_estoque
    ADD CONSTRAINT log_alteracoes_estoque_pkey PRIMARY KEY (id);


--
-- Name: log_alteracoes_quantidade_sc log_alteracoes_quantidade_sc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_alteracoes_quantidade_sc
    ADD CONSTRAINT log_alteracoes_quantidade_sc_pkey PRIMARY KEY (id);


--
-- Name: log_estornos_entrada log_estornos_entrada_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_estornos_entrada
    ADD CONSTRAINT log_estornos_entrada_pkey PRIMARY KEY (id);


--
-- Name: log_exclusoes_item_sc log_exclusoes_item_sc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_exclusoes_item_sc
    ADD CONSTRAINT log_exclusoes_item_sc_pkey PRIMARY KEY (id);


--
-- Name: materiais materiais_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materiais
    ADD CONSTRAINT materiais_pkey PRIMARY KEY (codigo);


--
-- Name: material_endereco material_endereco_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_endereco
    ADD CONSTRAINT material_endereco_pkey PRIMARY KEY (cod_material, endereco_id);


--
-- Name: movimentos_ferramentaria movimentos_ferramentaria_chave_idempotencia_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentos_ferramentaria
    ADD CONSTRAINT movimentos_ferramentaria_chave_idempotencia_key UNIQUE (chave_idempotencia);


--
-- Name: movimentos_ferramentaria movimentos_ferramentaria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentos_ferramentaria
    ADD CONSTRAINT movimentos_ferramentaria_pkey PRIMARY KEY (id);


--
-- Name: patrimonios_ferramenta patrimonios_ferramenta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patrimonios_ferramenta
    ADD CONSTRAINT patrimonios_ferramenta_pkey PRIMARY KEY (numero);


--
-- Name: posse_ferramenta posse_ferramenta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta
    ADD CONSTRAINT posse_ferramenta_pkey PRIMARY KEY (id);


--
-- Name: saidas saidas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.saidas
    ADD CONSTRAINT saidas_pkey PRIMARY KEY (numero, item);


--
-- Name: solicitacoes_cadastro solicitacoes_cadastro_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacoes_cadastro
    ADD CONSTRAINT solicitacoes_cadastro_pkey PRIMARY KEY (codigo);


--
-- Name: solicitacoes_compra solicitacoes_compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacoes_compra
    ADD CONSTRAINT solicitacoes_compra_pkey PRIMARY KEY (numero, item);


--
-- Name: solicitacoes_correcao_entrada solicitacoes_correcao_entrada_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacoes_correcao_entrada
    ADD CONSTRAINT solicitacoes_correcao_entrada_pkey PRIMARY KEY (id);


--
-- Name: solicitacoes_separacao solicitacoes_separacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitacoes_separacao
    ADD CONSTRAINT solicitacoes_separacao_pkey PRIMARY KEY (numero);


--
-- Name: subconjuntos subconjuntos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subconjuntos
    ADD CONSTRAINT subconjuntos_pkey PRIMARY KEY (codigo);


--
-- Name: termos_ferramenta termos_ferramenta_chave_idempotencia_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.termos_ferramenta
    ADD CONSTRAINT termos_ferramenta_chave_idempotencia_key UNIQUE (chave_idempotencia);


--
-- Name: termos_ferramenta termos_ferramenta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.termos_ferramenta
    ADD CONSTRAINT termos_ferramenta_pkey PRIMARY KEY (numero);


--
-- Name: tipos_ferramenta tipos_ferramenta_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipos_ferramenta
    ADD CONSTRAINT tipos_ferramenta_pkey PRIMARY KEY (codigo);


--
-- Name: tipos_localizacao tipos_localizacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tipos_localizacao
    ADD CONSTRAINT tipos_localizacao_pkey PRIMARY KEY (codigo);


--
-- Name: transacoes transacoes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacoes
    ADD CONSTRAINT transacoes_pkey PRIMARY KEY (codigo);


--
-- Name: transferencias_cd transferencias_cd_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferencias_cd
    ADD CONSTRAINT transferencias_cd_pkey PRIMARY KEY (id);


--
-- Name: unidades_medida unidades_medida_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades_medida
    ADD CONSTRAINT unidades_medida_pkey PRIMARY KEY (codigo);


--
-- Name: enderecos uq_enderecos_cd_id; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enderecos
    ADD CONSTRAINT uq_enderecos_cd_id UNIQUE (cod_cd, id);


--
-- Name: enderecos uq_enderecos_posicao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enderecos
    ADD CONSTRAINT uq_enderecos_posicao UNIQUE (cod_cd, rua, predio, nivel, apartamento);


--
-- Name: usuario_papeis usuario_papeis_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_papeis
    ADD CONSTRAINT usuario_papeis_pkey PRIMARY KEY (id);


--
-- Name: usuario_transacoes usuario_transacoes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_transacoes
    ADD CONSTRAINT usuario_transacoes_pkey PRIMARY KEY (usuario_id, transacao_codigo);


--
-- Name: usuarios usuarios_nome_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_nome_key UNIQUE (nome);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: messages messages_payload_exclusive; Type: CHECK CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages
    ADD CONSTRAINT messages_payload_exclusive CHECK (((payload IS NULL) OR (binary_payload IS NULL))) NOT VALID;


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: subscription pk_subscription; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_pkey PRIMARY KEY (bucket_id);


--
-- Name: buckets_analytics buckets_analytics_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_analytics
    ADD CONSTRAINT buckets_analytics_pkey PRIMARY KEY (id);


--
-- Name: buckets buckets_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets
    ADD CONSTRAINT buckets_pkey PRIMARY KEY (id);


--
-- Name: buckets_vectors buckets_vectors_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_vectors
    ADD CONSTRAINT buckets_vectors_pkey PRIMARY KEY (id);


--
-- Name: lifecycle_abandoned_artifacts lifecycle_abandoned_artifacts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.lifecycle_abandoned_artifacts
    ADD CONSTRAINT lifecycle_abandoned_artifacts_pkey PRIMARY KEY (bucket_id, key);


--
-- Name: migrations migrations_name_key; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_name_key UNIQUE (name);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: objects objects_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_pkey PRIMARY KEY (id);


--
-- Name: vector_indexes vector_indexes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_pkey PRIMARY KEY (id);


--
-- Name: audit_logs_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);


--
-- Name: confirmation_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX confirmation_token_idx ON auth.users USING btree (confirmation_token) WHERE ((confirmation_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: custom_oauth_providers_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_created_at_idx ON auth.custom_oauth_providers USING btree (created_at);


--
-- Name: custom_oauth_providers_enabled_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_enabled_idx ON auth.custom_oauth_providers USING btree (enabled);


--
-- Name: custom_oauth_providers_identifier_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_identifier_idx ON auth.custom_oauth_providers USING btree (identifier);


--
-- Name: custom_oauth_providers_provider_type_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_provider_type_idx ON auth.custom_oauth_providers USING btree (provider_type);


--
-- Name: email_change_token_current_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_current_idx ON auth.users USING btree (email_change_token_current) WHERE ((email_change_token_current)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_new_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_new_idx ON auth.users USING btree (email_change_token_new) WHERE ((email_change_token_new)::text !~ '^[0-9 ]*$'::text);


--
-- Name: factor_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX factor_id_created_at_idx ON auth.mfa_factors USING btree (user_id, created_at);


--
-- Name: flow_state_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX flow_state_created_at_idx ON auth.flow_state USING btree (created_at DESC);


--
-- Name: identities_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);


--
-- Name: INDEX identities_email_idx; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.identities_email_idx IS 'Auth: Ensures indexed queries on the email column';


--
-- Name: identities_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);


--
-- Name: idx_auth_code; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_auth_code ON auth.flow_state USING btree (auth_code);


--
-- Name: idx_oauth_client_states_created_at; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_oauth_client_states_created_at ON auth.oauth_client_states USING btree (created_at);


--
-- Name: idx_user_id_auth_method; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_user_id_auth_method ON auth.flow_state USING btree (user_id, authentication_method);


--
-- Name: mfa_challenge_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);


--
-- Name: mfa_factors_user_friendly_name_unique; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX mfa_factors_user_friendly_name_unique ON auth.mfa_factors USING btree (friendly_name, user_id) WHERE (TRIM(BOTH FROM friendly_name) <> ''::text);


--
-- Name: mfa_factors_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_factors_user_id_idx ON auth.mfa_factors USING btree (user_id);


--
-- Name: mfa_recovery_codes_set_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_recovery_codes_set_id_idx ON auth.mfa_recovery_codes USING btree (mfa_recovery_code_set_id);


--
-- Name: oauth_auth_pending_exp_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_auth_pending_exp_idx ON auth.oauth_authorizations USING btree (expires_at) WHERE (status = 'pending'::auth.oauth_authorization_status);


--
-- Name: oauth_clients_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_clients_deleted_at_idx ON auth.oauth_clients USING btree (deleted_at);


--
-- Name: oauth_consents_active_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_client_idx ON auth.oauth_consents USING btree (client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_active_user_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_user_client_idx ON auth.oauth_consents USING btree (user_id, client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_user_order_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_user_order_idx ON auth.oauth_consents USING btree (user_id, granted_at DESC);


--
-- Name: one_time_tokens_link_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_link_token_hash_hash_idx ON auth.one_time_tokens USING hash (link_token_hash);


--
-- Name: one_time_tokens_relates_to_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_relates_to_hash_idx ON auth.one_time_tokens USING hash (relates_to);


--
-- Name: one_time_tokens_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_token_hash_hash_idx ON auth.one_time_tokens USING hash (token_hash);


--
-- Name: one_time_tokens_user_id_token_type_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX one_time_tokens_user_id_token_type_key ON auth.one_time_tokens USING btree (user_id, token_type);


--
-- Name: reauthentication_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX reauthentication_token_idx ON auth.users USING btree (reauthentication_token) WHERE ((reauthentication_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: recovery_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX recovery_token_idx ON auth.users USING btree (recovery_token) WHERE ((recovery_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: refresh_tokens_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_idx ON auth.refresh_tokens USING btree (instance_id);


--
-- Name: refresh_tokens_instance_id_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_user_id_idx ON auth.refresh_tokens USING btree (instance_id, user_id);


--
-- Name: refresh_tokens_parent_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_parent_idx ON auth.refresh_tokens USING btree (parent);


--
-- Name: refresh_tokens_session_id_revoked_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_session_id_revoked_idx ON auth.refresh_tokens USING btree (session_id, revoked);


--
-- Name: refresh_tokens_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_updated_at_idx ON auth.refresh_tokens USING btree (updated_at DESC);


--
-- Name: saml_providers_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);


--
-- Name: saml_relay_states_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_created_at_idx ON auth.saml_relay_states USING btree (created_at DESC);


--
-- Name: saml_relay_states_for_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_for_email_idx ON auth.saml_relay_states USING btree (for_email);


--
-- Name: saml_relay_states_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_sso_provider_id_idx ON auth.saml_relay_states USING btree (sso_provider_id);


--
-- Name: scim_tokens_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_expires_at_idx ON auth.scim_tokens USING btree (expires_at);


--
-- Name: scim_tokens_revoked_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_revoked_at_idx ON auth.scim_tokens USING btree (revoked_at);


--
-- Name: scim_tokens_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_sso_provider_id_idx ON auth.scim_tokens USING btree (sso_provider_id);


--
-- Name: scim_tokens_token_hash_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_tokens_token_hash_key ON auth.scim_tokens USING btree (token_hash);


--
-- Name: scim_users_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_created_at_idx ON auth.scim_users USING btree (sso_provider_id, created_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_deleted_at_idx ON auth.scim_users USING btree (deleted_at);


--
-- Name: scim_users_external_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_external_id_key ON auth.scim_users USING btree (sso_provider_id, external_id) WHERE ((external_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: scim_users_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_id_idx ON auth.scim_users USING btree (sso_provider_id, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_sso_provider_id_idx ON auth.scim_users USING btree (sso_provider_id);


--
-- Name: scim_users_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_updated_at_idx ON auth.scim_users USING btree (sso_provider_id, updated_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_id_idx ON auth.scim_users USING btree (user_id);


--
-- Name: scim_users_user_name_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_name_idx ON auth.scim_users USING btree (sso_provider_id, user_name COLLATE "C", id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_name_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_user_name_key ON auth.scim_users USING btree (sso_provider_id, user_name) WHERE (deleted_at IS NULL);


--
-- Name: sessions_not_after_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_not_after_idx ON auth.sessions USING btree (not_after DESC);


--
-- Name: sessions_oauth_client_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_oauth_client_id_idx ON auth.sessions USING btree (oauth_client_id);


--
-- Name: sessions_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_user_id_idx ON auth.sessions USING btree (user_id);


--
-- Name: sso_domains_domain_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_domains_domain_idx ON auth.sso_domains USING btree (lower(domain));


--
-- Name: sso_domains_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_domains_sso_provider_id_idx ON auth.sso_domains USING btree (sso_provider_id);


--
-- Name: sso_providers_resource_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_providers_resource_id_idx ON auth.sso_providers USING btree (lower(resource_id));


--
-- Name: sso_providers_resource_id_pattern_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_providers_resource_id_pattern_idx ON auth.sso_providers USING btree (resource_id text_pattern_ops);


--
-- Name: unique_phone_factor_per_user; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX unique_phone_factor_per_user ON auth.mfa_factors USING btree (user_id, phone);


--
-- Name: user_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX user_id_created_at_idx ON auth.sessions USING btree (user_id, created_at);


--
-- Name: users_email_partial_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX users_email_partial_key ON auth.users USING btree (email) WHERE (is_sso_user = false);


--
-- Name: INDEX users_email_partial_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.users_email_partial_key IS 'Auth: A partial unique index that applies only when is_sso_user is false';


--
-- Name: users_instance_id_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_email_idx ON auth.users USING btree (instance_id, lower((email)::text));


--
-- Name: users_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_idx ON auth.users USING btree (instance_id);


--
-- Name: users_is_anonymous_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_is_anonymous_idx ON auth.users USING btree (is_anonymous);


--
-- Name: webauthn_challenges_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_expires_at_idx ON auth.webauthn_challenges USING btree (expires_at);


--
-- Name: webauthn_challenges_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_user_id_idx ON auth.webauthn_challenges USING btree (user_id);


--
-- Name: webauthn_credentials_credential_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX webauthn_credentials_credential_id_key ON auth.webauthn_credentials USING btree (credential_id);


--
-- Name: webauthn_credentials_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_credentials_user_id_idx ON auth.webauthn_credentials USING btree (user_id);


--
-- Name: idx_correcao_entrada_documento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_correcao_entrada_documento ON public.solicitacoes_correcao_entrada USING btree (numero_documento);


--
-- Name: idx_correcao_entrada_solicitante; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_correcao_entrada_solicitante ON public.solicitacoes_correcao_entrada USING btree (solicitado_por);


--
-- Name: idx_correcao_entrada_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_correcao_entrada_status ON public.solicitacoes_correcao_entrada USING btree (status);


--
-- Name: idx_emprestimos_ferramenta_cod_ferramenta; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_emprestimos_ferramenta_cod_ferramenta ON public.emprestimos_ferramenta USING btree (cod_ferramenta);


--
-- Name: idx_emprestimos_ferramenta_prevista_devolucao; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_emprestimos_ferramenta_prevista_devolucao ON public.emprestimos_ferramenta USING btree (data_prevista_devolucao);


--
-- Name: idx_emprestimos_ferramenta_tecnico; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_emprestimos_ferramenta_tecnico ON public.emprestimos_ferramenta USING btree (tecnico);


--
-- Name: idx_enderecos_cd_codigo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_enderecos_cd_codigo ON public.enderecos USING btree (cod_cd, codigo);


--
-- Name: idx_entradas_cod_material; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entradas_cod_material ON public.entradas USING btree (cod_material);


--
-- Name: idx_entradas_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entradas_data ON public.entradas USING btree (data);


--
-- Name: idx_entradas_documento_fornecedor; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entradas_documento_fornecedor ON public.entradas USING btree (numero_documento, cod_fornecedor);


--
-- Name: idx_entradas_numero_doc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entradas_numero_doc ON public.entradas USING btree (numero_documento);


--
-- Name: idx_entradas_numero_sc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entradas_numero_sc ON public.entradas USING btree (numero_solicitacao) WHERE (numero_solicitacao IS NOT NULL);


--
-- Name: idx_entradas_tipo_lancamento; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_entradas_tipo_lancamento ON public.entradas USING btree (tipo_entrada, data_lancamento);


--
-- Name: idx_estoque_cd_cd_mix; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_estoque_cd_cd_mix ON public.estoque_cd USING btree (cod_cd, status_mix);


--
-- Name: idx_fornecedores_cnpj; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_fornecedores_cnpj ON public.fornecedores USING btree (cnpj_cpf);


--
-- Name: idx_hist_sc_numero_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_sc_numero_status ON public.historico_status_compra USING btree (numero, status_novo);


--
-- Name: idx_hist_status_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_status_data ON public.historico_status_compra USING btree (data_hora);


--
-- Name: idx_hist_status_novo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_status_novo ON public.historico_status_compra USING btree (status_novo);


--
-- Name: idx_hist_status_numero; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_status_numero ON public.historico_status_compra USING btree (numero);


--
-- Name: idx_hist_status_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_hist_status_usuario ON public.historico_status_compra USING btree (usuario);


--
-- Name: idx_historico_status_separacao_numero; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_historico_status_separacao_numero ON public.historico_status_separacao USING btree (numero);


--
-- Name: idx_itens_separacao_numero; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_itens_separacao_numero ON public.itens_solicitacao_separacao USING btree (numero);


--
-- Name: idx_log_alertas_compras_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_alertas_compras_usuario ON public.log_alertas_compras USING btree (usuario, data_hora DESC);


--
-- Name: idx_log_estornos_entrada_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_estornos_entrada_id ON public.log_estornos_entrada USING btree (entrada_id);


--
-- Name: idx_log_exclusao_sc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_exclusao_sc ON public.log_exclusoes_item_sc USING btree (sc_numero, sc_item);


--
-- Name: idx_log_exclusao_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_exclusao_usuario ON public.log_exclusoes_item_sc USING btree (excluido_por);


--
-- Name: idx_log_qtd_sc; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_qtd_sc ON public.log_alteracoes_quantidade_sc USING btree (sc_numero, sc_item);


--
-- Name: idx_log_qtd_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_qtd_usuario ON public.log_alteracoes_quantidade_sc USING btree (alterado_por);


--
-- Name: idx_materiais_categoria; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_materiais_categoria ON public.materiais USING btree (categoria);


--
-- Name: idx_materiais_cod_subconjunto; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_materiais_cod_subconjunto ON public.materiais USING btree (cod_subconjunto);


--
-- Name: idx_materiais_descricao; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_materiais_descricao ON public.materiais USING btree (descricao);


--
-- Name: idx_materiais_localizacao; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_materiais_localizacao ON public.materiais USING btree (localizacao);


--
-- Name: idx_material_endereco_end; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_material_endereco_end ON public.material_endereco USING btree (endereco_id);


--
-- Name: idx_material_endereco_mat_cd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_material_endereco_mat_cd ON public.material_endereco USING btree (cod_material, cod_cd);


--
-- Name: idx_saidas_cod_material; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_saidas_cod_material ON public.saidas USING btree (cod_material);


--
-- Name: idx_saidas_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_saidas_data ON public.saidas USING btree (data);


--
-- Name: idx_saidas_numero; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_saidas_numero ON public.saidas USING btree (numero);


--
-- Name: idx_saidas_numero_chamado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_saidas_numero_chamado ON public.saidas USING btree (numero_chamado) WHERE (numero_chamado IS NOT NULL);


--
-- Name: idx_sc_cod_material; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sc_cod_material ON public.solicitacoes_compra USING btree (cod_material);


--
-- Name: idx_sc_comprador_desig; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sc_comprador_desig ON public.solicitacoes_compra USING btree (comprador_designado);


--
-- Name: idx_sc_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sc_status ON public.solicitacoes_compra USING btree (status);


--
-- Name: idx_solicitacoes_compra_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_solicitacoes_compra_data ON public.solicitacoes_compra USING btree (data);


--
-- Name: idx_solicitacoes_compra_numero; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_solicitacoes_compra_numero ON public.solicitacoes_compra USING btree (numero);


--
-- Name: idx_solicitacoes_separacao_numero_chamado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_solicitacoes_separacao_numero_chamado ON public.solicitacoes_separacao USING btree (numero_chamado) WHERE (numero_chamado IS NOT NULL);


--
-- Name: idx_solicitacoes_separacao_responsavel; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_solicitacoes_separacao_responsavel ON public.solicitacoes_separacao USING btree (responsavel);


--
-- Name: idx_solicitacoes_separacao_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_solicitacoes_separacao_status ON public.solicitacoes_separacao USING btree (status);


--
-- Name: idx_subconjuntos_categoria; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_subconjuntos_categoria ON public.subconjuntos USING btree (cod_categoria);


--
-- Name: ix_colaboradores_filial; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_colaboradores_filial ON public.colaboradores USING btree (cod_filial, ativo);


--
-- Name: ix_inv_eventos; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inv_eventos ON public.inventario_eventos USING btree (inventario_id, criado_em);


--
-- Name: ix_inv_itens_mat; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inv_itens_mat ON public.inventario_itens USING btree (cod_material, contado_em);


--
-- Name: ix_inv_itens_recont; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inv_itens_recont ON public.inventario_itens USING btree (recontagem_responsavel, status);


--
-- Name: ix_inventarios_cd; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inventarios_cd ON public.inventarios USING btree (cod_cd, status);


--
-- Name: ix_inventarios_resp; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_inventarios_resp ON public.inventarios USING btree (responsavel, status);


--
-- Name: ix_kits_ferramenta_itens_ferr; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_kits_ferramenta_itens_ferr ON public.kits_ferramenta_itens USING btree (cod_ferramenta);


--
-- Name: ix_mov_ferramentaria; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_mov_ferramentaria ON public.movimentos_ferramentaria USING btree (cod_ferramenta, criado_em DESC);


--
-- Name: ix_patrimonios_ferramenta; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_patrimonios_ferramenta ON public.patrimonios_ferramenta USING btree (cod_ferramenta, situacao);


--
-- Name: ix_posse_ferramenta_ferramenta; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_posse_ferramenta_ferramenta ON public.posse_ferramenta USING btree (cod_ferramenta, situacao);


--
-- Name: ix_posse_ferramenta_matricula; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_posse_ferramenta_matricula ON public.posse_ferramenta USING btree (matricula, situacao);


--
-- Name: ix_posse_ferramenta_termo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_posse_ferramenta_termo ON public.posse_ferramenta USING btree (termo_origem);


--
-- Name: ix_termos_ferramenta_lote; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_termos_ferramenta_lote ON public.termos_ferramenta USING btree (lote) WHERE (lote IS NOT NULL);


--
-- Name: ix_termos_ferramenta_matricula; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_termos_ferramenta_matricula ON public.termos_ferramenta USING btree (matricula, criado_em DESC);


--
-- Name: uq_subconjuntos_nome_categoria; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_subconjuntos_nome_categoria ON public.subconjuntos USING btree (cod_categoria, upper(nome));


--
-- Name: ux_kits_ferramenta_nome; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_kits_ferramenta_nome ON public.kits_ferramenta USING btree (upper(nome));


--
-- Name: ux_posse_patrimonio_em_posse; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_posse_patrimonio_em_posse ON public.posse_ferramenta USING btree (patrimonio) WHERE ((situacao = 'EM_POSSE'::text) AND (patrimonio IS NOT NULL));


--
-- Name: ux_usuario_papeis; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_usuario_papeis ON public.usuario_papeis USING btree (usuario_id, papel, COALESCE(cod_cd, '*'::text));


--
-- Name: ix_realtime_subscription_entity; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);


--
-- Name: messages_replay_index; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX messages_replay_index ON ONLY realtime.messages USING btree (topic, inserted_at DESC, COALESCE(expires_at, 'infinity'::timestamp without time zone)) WHERE ((extension = 'broadcast'::text) AND (private = true));


--
-- Name: subscription_subscription_id_entity_filters_hash_key; Type: INDEX; Schema: realtime; Owner: -
--

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_hash_key ON realtime.subscription USING btree (subscription_id, entity, realtime.filters_hash(filters), action_filter, COALESCE(selected_columns, '{}'::text[]));


--
-- Name: bname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);


--
-- Name: bucket_lifecycle_states_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX bucket_lifecycle_states_due_idx ON storage.bucket_lifecycle_states USING btree (next_run_at, bucket_id) WHERE (next_run_at IS NOT NULL);


--
-- Name: buckets_analytics_unique_name_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: idx_multipart_uploads_list; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);


--
-- Name: idx_multipart_uploads_parts_upload_part; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_parts_upload_part ON storage.s3_multipart_uploads_parts USING btree (upload_id, part_number);


--
-- Name: idx_objects_bucket_id_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");


--
-- Name: idx_objects_bucket_id_name_lower; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name_lower ON storage.objects USING btree (bucket_id, lower(name) COLLATE "C");


--
-- Name: idx_objects_current_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_current_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (archived_at IS NULL);


--
-- Name: idx_objects_delete_markers; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_delete_markers ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE is_delete_marker;


--
-- Name: idx_objects_null_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_null_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (NOT is_versioned);


--
-- Name: lifecycle_abandoned_artifacts_attempted_at_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX lifecycle_abandoned_artifacts_attempted_at_idx ON storage.lifecycle_abandoned_artifacts USING btree (attempted_at);


--
-- Name: name_prefix_search; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);


--
-- Name: objects_archived_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX objects_archived_due_idx ON storage.objects USING btree (bucket_id, archived_at, name COLLATE "C") INCLUDE (id, version, is_delete_marker) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_archived_order_uq; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_archived_order_uq ON storage.objects USING btree (bucket_id, name COLLATE "C", archived_at) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_bucket_id_name_version_key; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_bucket_id_name_version_key ON storage.objects USING btree (bucket_id, name COLLATE "C", version) NULLS NOT DISTINCT;


--
-- Name: vector_indexes_name_bucket_id_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);


--
-- Name: inventario_eventos tg_inv_eventos_imutavel; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER tg_inv_eventos_imutavel BEFORE DELETE OR UPDATE ON public.inventario_eventos FOR EACH ROW EXECUTE FUNCTION public.inv_eventos_imutavel();


--
-- Name: movimentos_ferramentaria tg_movimentos_ferramentaria_imutavel; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER tg_movimentos_ferramentaria_imutavel BEFORE DELETE OR UPDATE ON public.movimentos_ferramentaria FOR EACH ROW EXECUTE FUNCTION public.ferr_movimentos_imutavel();


--
-- Name: estoque_cd trg_estoque_cd_reativar_sob_demanda; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_estoque_cd_reativar_sob_demanda BEFORE INSERT OR UPDATE ON public.estoque_cd FOR EACH ROW EXECUTE FUNCTION public.fn_estoque_cd_reativar_sob_demanda();


--
-- Name: subscription tr_check_filters; Type: TRIGGER; Schema: realtime; Owner: -
--

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();


--
-- Name: buckets enforce_bucket_name_length_trigger; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();


--
-- Name: buckets enforce_versioning_status_transition; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_versioning_status_transition BEFORE UPDATE OF versioning_status ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_versioning_status_transition();


--
-- Name: buckets protect_active_lifecycle_states; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_active_lifecycle_states BEFORE DELETE ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_active_lifecycle_states();


--
-- Name: buckets protect_bucket_control_insert; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_insert BEFORE INSERT ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns('service_role');


--
-- Name: buckets protect_bucket_control_update; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update BEFORE UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns();


--
-- Name: buckets protect_bucket_control_update_role; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update_role AFTER UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_lifecycle_service_role('service_role');


--
-- Name: buckets protect_buckets_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_buckets_delete BEFORE DELETE ON storage.buckets FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects protect_objects_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_objects_delete BEFORE DELETE ON storage.objects FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects update_objects_updated_at; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();


--
-- Name: buckets wake_lifecycle_on_policy_write; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_policy_write AFTER INSERT OR UPDATE OF lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: buckets wake_lifecycle_on_versioning_enable; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_versioning_enable AFTER UPDATE OF versioning_status ON storage.buckets FOR EACH ROW WHEN ((new.lifecycle_configuration IS NOT NULL)) EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: identities identities_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: mfa_challenges mfa_challenges_auth_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_auth_factor_id_fkey FOREIGN KEY (factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_factors mfa_factors_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_fkey FOREIGN KEY (mfa_factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_codes mfa_recovery_codes_mfa_recovery_code_set_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_mfa_recovery_code_set_id_fkey FOREIGN KEY (mfa_recovery_code_set_id) REFERENCES auth.mfa_recovery_code_sets(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: one_time_tokens one_time_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: saml_providers saml_providers_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_flow_state_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_flow_state_id_fkey FOREIGN KEY (flow_state_id) REFERENCES auth.flow_state(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_tokens scim_tokens_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_oauth_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_oauth_client_id_fkey FOREIGN KEY (oauth_client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sso_domains sso_domains_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: webauthn_challenges webauthn_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: webauthn_credentials webauthn_credentials_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: emprestimos_ferramenta emprestimos_ferramenta_cod_ferramenta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.emprestimos_ferramenta
    ADD CONSTRAINT emprestimos_ferramenta_cod_ferramenta_fkey FOREIGN KEY (cod_ferramenta) REFERENCES public.ferramentas(codigo);


--
-- Name: enderecos enderecos_cod_cd_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.enderecos
    ADD CONSTRAINT enderecos_cod_cd_fkey FOREIGN KEY (cod_cd) REFERENCES public.centros_distribuicao(codigo);


--
-- Name: material_endereco fk_material_endereco_cd; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_endereco
    ADD CONSTRAINT fk_material_endereco_cd FOREIGN KEY (cod_cd, endereco_id) REFERENCES public.enderecos(cod_cd, id) ON DELETE RESTRICT;


--
-- Name: inventario_itens inventario_itens_inventario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inventario_itens
    ADD CONSTRAINT inventario_itens_inventario_id_fkey FOREIGN KEY (inventario_id) REFERENCES public.inventarios(id) ON DELETE RESTRICT;


--
-- Name: itens_solicitacao_separacao itens_solicitacao_separacao_numero_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.itens_solicitacao_separacao
    ADD CONSTRAINT itens_solicitacao_separacao_numero_fkey FOREIGN KEY (numero) REFERENCES public.solicitacoes_separacao(numero);


--
-- Name: kits_ferramenta_itens kits_ferramenta_itens_cod_ferramenta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kits_ferramenta_itens
    ADD CONSTRAINT kits_ferramenta_itens_cod_ferramenta_fkey FOREIGN KEY (cod_ferramenta) REFERENCES public.ferramentas(codigo);


--
-- Name: kits_ferramenta_itens kits_ferramenta_itens_id_kit_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kits_ferramenta_itens
    ADD CONSTRAINT kits_ferramenta_itens_id_kit_fkey FOREIGN KEY (id_kit) REFERENCES public.kits_ferramenta(id) ON DELETE CASCADE;


--
-- Name: materiais materiais_cod_subconjunto_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materiais
    ADD CONSTRAINT materiais_cod_subconjunto_fkey FOREIGN KEY (cod_subconjunto) REFERENCES public.subconjuntos(codigo);


--
-- Name: material_endereco material_endereco_cod_material_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_endereco
    ADD CONSTRAINT material_endereco_cod_material_fkey FOREIGN KEY (cod_material) REFERENCES public.materiais(codigo) ON DELETE CASCADE;


--
-- Name: movimentos_ferramentaria movimentos_ferramentaria_cod_ferramenta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.movimentos_ferramentaria
    ADD CONSTRAINT movimentos_ferramentaria_cod_ferramenta_fkey FOREIGN KEY (cod_ferramenta) REFERENCES public.ferramentas(codigo);


--
-- Name: patrimonios_ferramenta patrimonios_ferramenta_cod_ferramenta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.patrimonios_ferramenta
    ADD CONSTRAINT patrimonios_ferramenta_cod_ferramenta_fkey FOREIGN KEY (cod_ferramenta) REFERENCES public.ferramentas(codigo);


--
-- Name: posse_ferramenta posse_ferramenta_cod_ferramenta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta
    ADD CONSTRAINT posse_ferramenta_cod_ferramenta_fkey FOREIGN KEY (cod_ferramenta) REFERENCES public.ferramentas(codigo);


--
-- Name: posse_ferramenta posse_ferramenta_matricula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta
    ADD CONSTRAINT posse_ferramenta_matricula_fkey FOREIGN KEY (matricula) REFERENCES public.colaboradores(matricula);


--
-- Name: posse_ferramenta posse_ferramenta_patrimonio_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta
    ADD CONSTRAINT posse_ferramenta_patrimonio_fkey FOREIGN KEY (patrimonio) REFERENCES public.patrimonios_ferramenta(numero);


--
-- Name: posse_ferramenta posse_ferramenta_termo_baixa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta
    ADD CONSTRAINT posse_ferramenta_termo_baixa_fkey FOREIGN KEY (termo_baixa) REFERENCES public.termos_ferramenta(numero);


--
-- Name: posse_ferramenta posse_ferramenta_termo_origem_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.posse_ferramenta
    ADD CONSTRAINT posse_ferramenta_termo_origem_fkey FOREIGN KEY (termo_origem) REFERENCES public.termos_ferramenta(numero);


--
-- Name: subconjuntos subconjuntos_cod_categoria_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subconjuntos
    ADD CONSTRAINT subconjuntos_cod_categoria_fkey FOREIGN KEY (cod_categoria) REFERENCES public.categorias(codigo);


--
-- Name: termos_ferramenta termos_ferramenta_matricula_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.termos_ferramenta
    ADD CONSTRAINT termos_ferramenta_matricula_fkey FOREIGN KEY (matricula) REFERENCES public.colaboradores(matricula);


--
-- Name: usuario_papeis usuario_papeis_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_papeis
    ADD CONSTRAINT usuario_papeis_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: usuario_transacoes usuario_transacoes_transacao_codigo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_transacoes
    ADD CONSTRAINT usuario_transacoes_transacao_codigo_fkey FOREIGN KEY (transacao_codigo) REFERENCES public.transacoes(codigo);


--
-- Name: usuario_transacoes usuario_transacoes_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario_transacoes
    ADD CONSTRAINT usuario_transacoes_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id) ON DELETE CASCADE;


--
-- Name: objects objects_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_upload_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES storage.s3_multipart_uploads(id) ON DELETE CASCADE;


--
-- Name: vector_indexes vector_indexes_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets_vectors(id);


--
-- Name: audit_log_entries; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.audit_log_entries ENABLE ROW LEVEL SECURITY;

--
-- Name: flow_state; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.flow_state ENABLE ROW LEVEL SECURITY;

--
-- Name: identities; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.identities ENABLE ROW LEVEL SECURITY;

--
-- Name: instances; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.instances ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_amr_claims; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_amr_claims ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_challenges; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_factors; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_factors ENABLE ROW LEVEL SECURITY;

--
-- Name: one_time_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.one_time_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: refresh_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.refresh_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_relay_states; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_relay_states ENABLE ROW LEVEL SECURITY;

--
-- Name: schema_migrations; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.schema_migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: sessions; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_domains; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_domains ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.users ENABLE ROW LEVEL SECURITY;

--
-- Name: colaboradores; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.colaboradores ENABLE ROW LEVEL SECURITY;

--
-- Name: configuracoes_sistema; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.configuracoes_sistema ENABLE ROW LEVEL SECURITY;

--
-- Name: emprestimos_ferramenta; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.emprestimos_ferramenta ENABLE ROW LEVEL SECURITY;

--
-- Name: enderecos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.enderecos ENABLE ROW LEVEL SECURITY;

--
-- Name: ferramentas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ferramentas ENABLE ROW LEVEL SECURITY;

--
-- Name: historico_status_separacao; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.historico_status_separacao ENABLE ROW LEVEL SECURITY;

--
-- Name: inventario_eventos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.inventario_eventos ENABLE ROW LEVEL SECURITY;

--
-- Name: inventario_itens; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.inventario_itens ENABLE ROW LEVEL SECURITY;

--
-- Name: inventarios; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.inventarios ENABLE ROW LEVEL SECURITY;

--
-- Name: itens_solicitacao_separacao; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.itens_solicitacao_separacao ENABLE ROW LEVEL SECURITY;

--
-- Name: kits_ferramenta; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.kits_ferramenta ENABLE ROW LEVEL SECURITY;

--
-- Name: kits_ferramenta_itens; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.kits_ferramenta_itens ENABLE ROW LEVEL SECURITY;

--
-- Name: log_alertas_compras; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.log_alertas_compras ENABLE ROW LEVEL SECURITY;

--
-- Name: log_estornos_entrada; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.log_estornos_entrada ENABLE ROW LEVEL SECURITY;

--
-- Name: log_exclusoes_item_sc; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.log_exclusoes_item_sc ENABLE ROW LEVEL SECURITY;

--
-- Name: material_endereco; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.material_endereco ENABLE ROW LEVEL SECURITY;

--
-- Name: movimentos_ferramentaria; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.movimentos_ferramentaria ENABLE ROW LEVEL SECURITY;

--
-- Name: patrimonios_ferramenta; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.patrimonios_ferramenta ENABLE ROW LEVEL SECURITY;

--
-- Name: posse_ferramenta; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.posse_ferramenta ENABLE ROW LEVEL SECURITY;

--
-- Name: solicitacoes_separacao; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.solicitacoes_separacao ENABLE ROW LEVEL SECURITY;

--
-- Name: subconjuntos; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.subconjuntos ENABLE ROW LEVEL SECURITY;

--
-- Name: termos_ferramenta; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.termos_ferramenta ENABLE ROW LEVEL SECURITY;

--
-- Name: tipos_ferramenta; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.tipos_ferramenta ENABLE ROW LEVEL SECURITY;

--
-- Name: usuario_papeis; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.usuario_papeis ENABLE ROW LEVEL SECURITY;

--
-- Name: messages; Type: ROW SECURITY; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: bucket_lifecycle_states; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.bucket_lifecycle_states ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_analytics; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_analytics ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_vectors; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_vectors ENABLE ROW LEVEL SECURITY;

--
-- Name: lifecycle_abandoned_artifacts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.lifecycle_abandoned_artifacts ENABLE ROW LEVEL SECURITY;

--
-- Name: migrations; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: objects; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads_parts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads_parts ENABLE ROW LEVEL SECURITY;

--
-- Name: vector_indexes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.vector_indexes ENABLE ROW LEVEL SECURITY;

--
-- Name: supabase_realtime; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime WITH (publish = 'insert, update, delete, truncate');


--
-- Name: issue_graphql_placeholder; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop
         WHEN TAG IN ('DROP EXTENSION')
   EXECUTE FUNCTION extensions.set_graphql_placeholder();


--
-- Name: issue_pg_cron_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_cron_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_cron_access();


--
-- Name: issue_pg_graphql_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_graphql_access ON ddl_command_end
         WHEN TAG IN ('CREATE FUNCTION')
   EXECUTE FUNCTION extensions.grant_pg_graphql_access();


--
-- Name: issue_pg_net_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_net_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_net_access();


--
-- Name: pgrst_ddl_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_ddl_watch ON ddl_command_end
   EXECUTE FUNCTION extensions.pgrst_ddl_watch();


--
-- Name: pgrst_drop_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_drop_watch ON sql_drop
   EXECUTE FUNCTION extensions.pgrst_drop_watch();


--
-- PostgreSQL database dump complete
--

\unrestrict hWk5b2ieKi0BLDEo20kD56gDWPWGSm0dG94OuaWidbjBpXaPKu9MFzgSG7xeFhI

