-- ==============================================================================
-- MIGRATION: Update Role Petugas Bus
-- Dari: 'tour_leader' | 'pembimbing'
-- Menjadi: 'tour_leader' | 'koordinator' | 'wakil_koordinator'
--
-- Jalankan script ini di Supabase SQL Editor:
-- https://supabase.com/dashboard → pilih project → SQL Editor → New Query
-- ==============================================================================

-- LANGKAH 1: Update data lama 'pembimbing' → 'koordinator' di bus_staff_assignments
UPDATE bus_staff_assignments
SET role = 'koordinator'
WHERE role = 'pembimbing';

-- LANGKAH 2: Update data lama 'pembimbing' → 'koordinator' di bus_seats
UPDATE bus_seats
SET role = 'koordinator'
WHERE role = 'pembimbing';

-- LANGKAH 3: Hapus constraint lama dan buat yang baru di bus_staff_assignments
ALTER TABLE bus_staff_assignments
  DROP CONSTRAINT IF EXISTS bus_staff_assignments_role_check;

ALTER TABLE bus_staff_assignments
  ADD CONSTRAINT bus_staff_assignments_role_check
  CHECK (role IN ('tour_leader', 'koordinator', 'wakil_koordinator'));

-- LANGKAH 4: Hapus constraint lama dan buat yang baru di bus_seats
ALTER TABLE bus_seats
  DROP CONSTRAINT IF EXISTS bus_seats_role_check;

ALTER TABLE bus_seats
  ADD CONSTRAINT bus_seats_role_check
  CHECK (role IN ('empty', 'jamaah', 'tour_leader', 'koordinator', 'wakil_koordinator', 'driver', 'door', 'facility'));

-- VERIFIKASI: Cek hasil update
SELECT 'bus_staff_assignments' AS tabel, role, COUNT(*) AS jumlah
FROM bus_staff_assignments
GROUP BY role
UNION ALL
SELECT 'bus_seats' AS tabel, role, COUNT(*) AS jumlah
FROM bus_seats
WHERE role NOT IN ('empty', 'jamaah', 'driver', 'door', 'facility')
GROUP BY role;
