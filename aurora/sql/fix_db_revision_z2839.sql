-- Aligns classicmangos on the core revision z2837 when classic-db is ahead (z2839, ImmunityFlags).
-- Only run this while src/shared/revision_sql.h still expects z2837.
ALTER TABLE creature_template DROP COLUMN ImmunityFlags;
ALTER TABLE db_version CHANGE COLUMN required_z2839_01_mangos_creature_immunity_flags required_z2837_01_mangos_gobject_near_link bit;
