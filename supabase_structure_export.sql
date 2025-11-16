-- ==============================================================
-- SCRIPT PARA OBTENER TODAS LAS ESTRUCTURAS DE SUPABASE
-- ==============================================================
-- Ejecuta este script en tu editor SQL de Supabase
-- para obtener un reporte completo de tu base de datos
-- ==============================================================

-- 1. INFORMACIÓN DE ESQUEMAS (SCHEMAS)
-- ==============================================================
SELECT '=== ESQUEMAS ===' as seccion;
SELECT
    schema_name,
    schema_owner
FROM information_schema.schemata
WHERE schema_name NOT IN ('pg_catalog', 'information_schema', 'pg_toast')
ORDER BY schema_name;

-- 2. TABLAS Y SUS COLUMNAS
-- ==============================================================
SELECT '=== TABLAS Y COLUMNAS ===' as seccion;
SELECT
    t.table_schema,
    t.table_name,
    c.column_name,
    c.ordinal_position,
    c.data_type,
    c.character_maximum_length,
    c.is_nullable,
    c.column_default
FROM information_schema.tables t
JOIN information_schema.columns c
    ON t.table_schema = c.table_schema
    AND t.table_name = c.table_name
WHERE t.table_schema NOT IN ('pg_catalog', 'information_schema')
    AND t.table_type = 'BASE TABLE'
ORDER BY t.table_schema, t.table_name, c.ordinal_position;

-- 3. CLAVES PRIMARIAS (PRIMARY KEYS)
-- ==============================================================
SELECT '=== CLAVES PRIMARIAS ===' as seccion;
SELECT
    tc.table_schema,
    tc.table_name,
    kcu.column_name,
    tc.constraint_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
WHERE tc.constraint_type = 'PRIMARY KEY'
    AND tc.table_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY tc.table_schema, tc.table_name;

-- 4. CLAVES FORÁNEAS (FOREIGN KEYS)
-- ==============================================================
SELECT '=== CLAVES FORÁNEAS ===' as seccion;
SELECT
    tc.table_schema,
    tc.table_name,
    kcu.column_name,
    ccu.table_schema AS foreign_table_schema,
    ccu.table_name AS foreign_table_name,
    ccu.column_name AS foreign_column_name,
    tc.constraint_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
JOIN information_schema.constraint_column_usage ccu
    ON ccu.constraint_name = tc.constraint_name
    AND ccu.table_schema = tc.table_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
    AND tc.table_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY tc.table_schema, tc.table_name;

-- 5. ÍNDICES
-- ==============================================================
SELECT '=== ÍNDICES ===' as seccion;
SELECT
    schemaname,
    tablename,
    indexname,
    indexdef
FROM pg_indexes
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename, indexname;

-- 6. VISTAS (VIEWS)
-- ==============================================================
SELECT '=== VISTAS ===' as seccion;
SELECT
    table_schema,
    table_name,
    view_definition
FROM information_schema.views
WHERE table_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY table_schema, table_name;

-- 7. FUNCIONES Y STORED PROCEDURES
-- ==============================================================
SELECT '=== FUNCIONES ===' as seccion;
SELECT
    n.nspname as schema_name,
    p.proname as function_name,
    pg_get_function_identity_arguments(p.oid) as arguments,
    CASE
        WHEN p.prokind = 'f' THEN 'FUNCTION'
        WHEN p.prokind = 'p' THEN 'PROCEDURE'
        WHEN p.prokind = 'a' THEN 'AGGREGATE'
        WHEN p.prokind = 'w' THEN 'WINDOW'
    END as function_type,
    pg_get_functiondef(p.oid) as definition
FROM pg_proc p
JOIN pg_namespace n ON p.pronamespace = n.oid
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
ORDER BY n.nspname, p.proname;

-- 8. TRIGGERS
-- ==============================================================
SELECT '=== TRIGGERS ===' as seccion;
SELECT
    trigger_schema,
    trigger_name,
    event_manipulation,
    event_object_table,
    action_statement,
    action_timing
FROM information_schema.triggers
WHERE trigger_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY trigger_schema, event_object_table, trigger_name;

-- 9. POLÍTICAS RLS (Row Level Security)
-- ==============================================================
SELECT '=== POLÍTICAS RLS ===' as seccion;
SELECT
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename, policyname;

-- 10. CONSTRAINTS (UNIQUE, CHECK)
-- ==============================================================
SELECT '=== CONSTRAINTS (UNIQUE, CHECK) ===' as seccion;
SELECT
    tc.table_schema,
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type,
    cc.check_clause
FROM information_schema.table_constraints tc
LEFT JOIN information_schema.check_constraints cc
    ON tc.constraint_name = cc.constraint_name
WHERE tc.constraint_type IN ('UNIQUE', 'CHECK')
    AND tc.table_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY tc.table_schema, tc.table_name, tc.constraint_type;

-- 11. SECUENCIAS (SEQUENCES)
-- ==============================================================
SELECT '=== SECUENCIAS ===' as seccion;
SELECT
    sequence_schema,
    sequence_name,
    data_type,
    start_value,
    minimum_value,
    maximum_value,
    increment
FROM information_schema.sequences
WHERE sequence_schema NOT IN ('pg_catalog', 'information_schema')
ORDER BY sequence_schema, sequence_name;

-- 12. ENUMS (Tipos Enumerados)
-- ==============================================================
SELECT '=== TIPOS ENUM ===' as seccion;
SELECT
    n.nspname as schema_name,
    t.typname as enum_name,
    e.enumlabel as enum_value
FROM pg_type t
JOIN pg_enum e ON t.oid = e.enumtypid
JOIN pg_namespace n ON t.typnamespace = n.oid
WHERE n.nspname NOT IN ('pg_catalog', 'information_schema')
ORDER BY n.nspname, t.typname, e.enumsortorder;

-- 13. EXTENSIONES INSTALADAS
-- ==============================================================
SELECT '=== EXTENSIONES ===' as seccion;
SELECT
    extname,
    extversion,
    extrelocatable,
    nspname as schema_name
FROM pg_extension
JOIN pg_namespace ON pg_extension.extnamespace = pg_namespace.oid
ORDER BY extname;

-- 14. RESUMEN DE ESTADÍSTICAS DE TABLAS
-- ==============================================================
SELECT '=== ESTADÍSTICAS DE TABLAS ===' as seccion;
SELECT
    schemaname,
    tablename,
    pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as total_size,
    pg_size_pretty(pg_relation_size(schemaname||'.'||tablename)) as table_size,
    pg_size_pretty(pg_indexes_size(schemaname||'.'||tablename)) as indexes_size
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC;

-- ==============================================================
-- FIN DEL SCRIPT
-- ==============================================================
