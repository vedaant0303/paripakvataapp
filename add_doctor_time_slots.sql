-- Add default time slots for all doctors
-- This script creates availability for Monday-Friday, 9 AM - 5 PM with 30-minute slots

-- First, delete any existing time slots to start fresh (optional)
-- DELETE FROM doctor_time_slots;

-- Add time slots for all doctors for weekdays (Monday-Friday)
-- day_of_week: 0=Sunday, 1=Monday, 2=Tuesday, 3=Wednesday, 4=Thursday, 5=Friday, 6=Saturday

-- Monday to Friday (1-5) for all doctors
INSERT INTO doctor_time_slots (doctor_id, day_of_week, start_time, end_time, slot_duration, is_available)
SELECT 
  d.id as doctor_id,
  dow as day_of_week,
  '09:00' as start_time,
  '17:00' as end_time,
  30 as slot_duration,
  true as is_available
FROM doctors d
CROSS JOIN generate_series(1, 5) as dow
WHERE NOT EXISTS (
  SELECT 1 FROM doctor_time_slots ts 
  WHERE ts.doctor_id = d.id AND ts.day_of_week = dow
);

-- Optional: Add Saturday slots (9 AM - 1 PM)
INSERT INTO doctor_time_slots (doctor_id, day_of_week, start_time, end_time, slot_duration, is_available)
SELECT 
  d.id as doctor_id,
  6 as day_of_week,
  '09:00' as start_time,
  '13:00' as end_time,
  30 as slot_duration,
  true as is_available
FROM doctors d
WHERE NOT EXISTS (
  SELECT 1 FROM doctor_time_slots ts 
  WHERE ts.doctor_id = d.id AND ts.day_of_week = 6
);

-- Verify the inserted data
SELECT 
  d.name as doctor_name,
  d.specialty,
  CASE ts.day_of_week
    WHEN 0 THEN 'Sunday'
    WHEN 1 THEN 'Monday'
    WHEN 2 THEN 'Tuesday'
    WHEN 3 THEN 'Wednesday'
    WHEN 4 THEN 'Thursday'
    WHEN 5 THEN 'Friday'
    WHEN 6 THEN 'Saturday'
  END as day_name,
  ts.start_time,
  ts.end_time,
  ts.slot_duration,
  ts.is_available
FROM doctor_time_slots ts
JOIN doctors d ON d.id = ts.doctor_id
ORDER BY d.name, ts.day_of_week;
