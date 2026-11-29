-- =====================================================================
-- SAMPLE PROJECT 3: Cleaning a Messy Dataset with SQL (raw data)
-- A deliberately messy fake sales export: mixed date formats, mixed
-- capitalisation, extra spaces, "RM 1,200" style amounts, duplicates,
-- missing values and bad rows. Fake data only. Written for SQLite.
-- Safe to re-run.
-- =====================================================================

DROP TABLE IF EXISTS raw_sales;

CREATE TABLE raw_sales (
    raw_id         INTEGER PRIMARY KEY,
    customer_name  TEXT,
    email          TEXT,
    phone          TEXT,
    city           TEXT,
    order_date     TEXT,
    amount         TEXT,
    status         TEXT
);

INSERT INTO raw_sales VALUES
(1,  'Aisyah Rahman',   'aisyah.r@example.com',     '012-345 6789',  'Johor Bahru',  '2026-01-05',  'RM 1,200.50', 'Completed'),
(2,  'aisyah rahman ',  'AISYAH.R@EXAMPLE.COM',     '+60123456789',  'JB',           '05/01/2026',  '1200.50',     'completed'),
(3,  'Daniel Lim',      'daniel.lim@example.com',   '0191234567',    'Kuala Lumpur', '18-Jan-2026', '350',         'COMPLETED '),
(4,  'Siti Nurhaliza',  ' siti.n@example.com ',     '011-2345 6789', 'Penang',       '2026-02-14',  '89.9',        'Cancelled'),
(5,  'Kumar Raj',       'kumar.raj@example.com',    '60172345678',   'johor baru',   '20/02/2026',  'RM 450',      'Done'),
(6,  'Mei Ling Tan',    'meiling.tan@example.com',  NULL,            'KL',           '2026-03-15',  '220.00',      'Pending'),
(7,  'Hafiz Ismail',    'hafiz.i@example.com',      '013 456 7890',  'Melaka',       '03/03/2026',  '-50',         'Completed'),
(8,  'Aisyah Rahman',   'aisyah.r@example.com',     '0123456789',    'Johor Bahru',  '28-Mar-2026', 'RM 780',      'Completed'),
(9,  'Daniel Lim',      'daniel.lim@example.com',   '019-123 4567',  'kuala lumpur', '03-Mar-2026', '1,050.00',    'completed'),
(10, 'Nurul Huda',      'nurul.h@example.com',      '014-567 8901',  'Pulau Pinang', '2026-04-09',  '310',         'Completed'),
(11, 'Nurul Huda',      NULL,                       '014-567 8901',  'Penang',       '2026-04-12',  '95',          'Completed'),
(12, 'Ravi Chandran',   'ravi.c@example.com',       '016-678 9012',  'Ipoh',         '2026-04-21',  NULL,          'Completed'),
(13, 'Farah Aziz',      'farah.a@example.com',      '017-789 0123',  'Melaka ',      '10/04/2026',  'RM 60',       'Cancelled'),
(14, 'Kumar Raj',       'kumar.raj@example.com',    '60172345678',   'Johor Bahru',  '15-Apr-2026', 'RM 450',      'Done'),
(15, 'Siti Nurhaliza',  'siti.n@example.com',       '011-2345 6789', 'PENANG',       '2026-04-30',  'RM 1,500',    'Completed'),
(16, 'Mei Ling Tan',    'meiling.tan@example.com',  '018-890 1234',  'Kuala Lumpur', '2026-05-02',  '275.5',       'pending'),
(17, 'Mei Ling Tan',    'meiling.tan@example.com',  '018-890 1234',  'Kuala Lumpur', '02/05/2026',  '275.50',      'Pending'),
(18, 'Hafiz Ismail',    'hafiz.i@example.com',      '013 456 7890',  'Melaka',       '2026-05-11',  '199.99',      'Completed'),
(19, 'Ravi Chandran',   'ravi.c@example.com',       '016-678 9012',  'Ipoh',         '2026-05-20',  'RM 820.00',   'Done'),
(20, 'Farah Aziz',      'farah.a@example.com',      '017-789 0123',  'Melaka',       '25/05/2026',  '140',         'Completed'),
(21, 'Test User',       'not-an-email',             '000',           'KL',           '2026-05-25',  '1',           'Completed'),
(22, 'Daniel Lim',      'daniel.lim@example.com',   '019-123 4567',  'Kuala Lumpur', 'N/A',         '500',         'Completed');

-- Sanity check (expect 22)
SELECT COUNT(*) AS raw_rows FROM raw_sales;
