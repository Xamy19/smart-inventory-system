-- ============================================================================
-- Smart Inventory & Sales Management System
-- File: backend/database/seed.sql
-- Purpose: Realistic deterministic seed dataset
--   * 5 users (2 admin, 3 staff) with genuine bcrypt hashes
--   * 10 categories, 20 suppliers, 100 products, 50 customers
--   * 100 purchases + 200 sales across 2026 (inserted chronologically)
--   * Triggers automatically populate products.stock_qty & stock_movements
--
-- Default demo credentials:
--   Admin: admin@smartinv.local / Admin@1234
--   Staff: rakib@smartinv.local / Staff@1234
-- ============================================================================

USE smart_inventory_db;
SET @app_user_id = 1;

-- 1. Users (5)
INSERT INTO users (user_id, full_name, email, password_hash, role, is_active) VALUES
  (1, 'Tariq Hasan', 'admin@smartinv.local', '$2b$10$Km69IVuIITsTWe.ylF8XfuQIUAV73KiC9bzjGko1EjhDdIaQK7j2C', 'admin', 1),
  (2, 'Nusrat Jahan', 'ops.admin@smartinv.local', '$2b$10$S06jivsFjVrqKKHIK4dElOtHPZ5x6WcbTJRP6Q1oZq23u0vXCLm0e', 'admin', 1),
  (3, 'Rakibul Islam', 'rakib@smartinv.local', '$2b$10$thWEwhYnKvUJKIUWYbelK.KGpU75p6/595p4YrlrgRvd8JZM4x1Oe', 'staff', 1),
  (4, 'Farhana Akter', 'farhana@smartinv.local', '$2b$10$P2rKzOds62Ii1ANDNid3xuO1y1mBh2CUKPHsRQyGEyFTgS8c8Amja', 'staff', 1),
  (5, 'Mahmudul Karim', 'mahmud@smartinv.local', '$2b$10$AzaUDCHsSKBSZKzU..9oo.Y.4QQ3mmrrJi6/b.KLxhvjP8pxGFAD6', 'staff', 1);

-- 2. Categories (10)
INSERT INTO categories (category_id, category_name, description) VALUES
  (1, 'Laptops & Computers', 'Desktops, laptops, mini-PCs, and workstation systems'),
  (2, 'Computer Accessories', 'Keyboards, mice, webcams, hubs, and docking stations'),
  (3, 'Networking Equipment', 'Routers, switches, access points, and patch cables'),
  (4, 'Storage & Memory', 'SSDs, HDDs, RAM modules, and flash drives'),
  (5, 'Monitors & Displays', 'Office, ultrawide, and high-refresh monitors'),
  (6, 'Printers & Scanners', 'Laser printers, inkjet MFPs, and barcode scanners'),
  (7, 'Audio & Peripherals', 'Headsets, microphones, and conference speakers'),
  (8, 'Power & UPS', 'UPS units, surge protectors, and power adapters'),
  (9, 'Smartphones & Tablets', 'Business smartphones, tablets, and styluses'),
  (10, 'Office Supplies', 'Toner cartridges, thermal paper, and cable organizers');

-- 3. Suppliers (20)
INSERT INTO suppliers (supplier_id, company_name, contact_name, email, phone, address, city, country, is_active) VALUES
  (1, 'Global Tech Distribution', 'Arif Chowdhury', 'sales@globaltechdist.com', '+880-1711-100001', '12 Motijheel C/A', 'Dhaka', 'Bangladesh', 1),
  (2, 'Ryans Wholesale Hub', 'Sadia Rahman', 'orders@ryanswholesale.com', '+880-1711-100002', '45 Elephant Road', 'Dhaka', 'Bangladesh', 1),
  (3, 'Apex IT Imports', 'Kamrul Hossain', 'supply@apexitimports.com', '+880-1711-100003', '88 Agrabad C/A', 'Chattogram', 'Bangladesh', 1),
  (4, 'Delta Byte Systems', 'Tanvir Ahmed', 'b2b@deltabyte.com', '+880-1711-100004', '19 Banani Road 11', 'Dhaka', 'Bangladesh', 1),
  (5, 'Horizon Electronics Ltd', 'Mehedi Hasan', 'procure@horizonelec.com', '+880-1711-100005', '73 Zindabazar', 'Sylhet', 'Bangladesh', 1),
  (6, 'Starlight Computing', 'Sharmin Sultana', 'trade@starlightcomp.com', '+880-1711-100006', '24 Gulshan Avenue', 'Dhaka', 'Bangladesh', 1),
  (7, 'Pacific Hardware Supply', 'Imran Kabir', 'info@pacifichardware.com', '+880-1711-100007', '5 GEC Circle', 'Chattogram', 'Bangladesh', 1),
  (8, 'Nova Digital Trading', 'Rashedul Alam', 'sales@novadigital.com', '+880-1711-100008', '102 Mirpur Road', 'Dhaka', 'Bangladesh', 1),
  (9, 'Metro Tech Partners', 'Taslima Nasrin', 'partner@metrotech.com', '+880-1711-100009', '31 Dhanmondi 27', 'Dhaka', 'Bangladesh', 1),
  (10, 'Silicon Valley Traders', 'Faisal Mahmud', 'orders@svtraders.com', '+880-1711-100010', '14 Uttara Sector 7', 'Dhaka', 'Bangladesh', 1),
  (11, 'Crescent Network Solutions', 'Anisur Rahman', 'supply@crescentnet.com', '+880-1711-100011', '9 Kawran Bazar', 'Dhaka', 'Bangladesh', 1),
  (12, 'Prime Storage Corp', 'Lubna Yasmin', 'sales@primestorage.com', '+880-1711-100012', '56 CDA Avenue', 'Chattogram', 'Bangladesh', 1),
  (13, 'Optima Display Systems', 'Sajidul Islam', 'b2b@optimadisplay.com', '+880-1711-100013', '77 Tejgaon I/A', 'Dhaka', 'Bangladesh', 1),
  (14, 'LaserPrint Distributors', 'Nayeem Uddin', 'orders@laserprintdist.com', '+880-1711-100014', '18 Khulna New Market', 'Khulna', 'Bangladesh', 1),
  (15, 'SoundWave Pro Audio', 'Jannatul Ferdous', 'trade@soundwavepro.com', '+880-1711-100015', '62 Panthapath', 'Dhaka', 'Bangladesh', 1),
  (16, 'PowerGuard Energy Tech', 'Zakir Hossain', 'sales@powerguard.com', '+880-1711-100016', '40 Rajshahi Zero Point', 'Rajshahi', 'Bangladesh', 1),
  (17, 'Mobility Direct BD', 'Ashikur Rahman', 'supply@mobilitydirect.com', '+880-1711-100017', '29 Bashundhara R/A', 'Dhaka', 'Bangladesh', 1),
  (18, 'OfficeMate Supply Co', 'Moushumi Begum', 'orders@officemate.com', '+880-1711-100018', '11 Farmgate', 'Dhaka', 'Bangladesh', 1),
  (19, 'Vertex Components Asia', 'Rezaul Karim', 'info@vertexcomp.com', '+880-1711-100019', '8 Chawkbazar', 'Chattogram', 'Bangladesh', 1),
  (20, 'Quantum Gear Logistics', 'Sabbir Ahmed', 'dispatch@quantumgear.com', '+880-1711-100020', '90 Bogura Satmatha', 'Bogura', 'Bangladesh', 1);

-- 4. Products (100) -- initial stock 0; populated via purchase triggers below
INSERT INTO products (product_id, sku, product_name, category_id, supplier_id, description, unit, cost_price, selling_price, stock_qty, reorder_level, is_active) VALUES
  (1, 'LAP-001', 'Dell Latitude 5440 i5', 1, 1, 'Dell Latitude 5440 i5 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 780.00, 920.00, 0, 5, 1),
  (2, 'LAP-002', 'HP ProBook 450 G10', 1, 2, 'HP ProBook 450 G10 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 720.00, 860.00, 0, 6, 1),
  (3, 'LAP-003', 'Lenovo ThinkPad E14 Gen 5', 1, 3, 'Lenovo ThinkPad E14 Gen 5 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 760.00, 895.00, 0, 5, 1),
  (4, 'LAP-004', 'Apple MacBook Air M2 13', 1, 4, 'Apple MacBook Air M2 13 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 980.00, 1149.00, 0, 4, 1),
  (5, 'LAP-005', 'ASUS ExpertBook B1 i7', 1, 5, 'ASUS ExpertBook B1 i7 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 810.00, 959.00, 0, 4, 1),
  (6, 'LAP-006', 'Acer Aspire 5 Ryzen 5', 1, 6, 'Acer Aspire 5 Ryzen 5 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 520.00, 629.00, 0, 6, 1),
  (7, 'LAP-007', 'Dell OptiPlex 7010 Mini', 1, 7, 'Dell OptiPlex 7010 Mini - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 610.00, 725.00, 0, 5, 1),
  (8, 'LAP-008', 'HP EliteDesk 800 G9', 1, 8, 'HP EliteDesk 800 G9 - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 690.00, 815.00, 0, 4, 1),
  (9, 'LAP-009', 'Lenovo ThinkCentre M70q', 1, 9, 'Lenovo ThinkCentre M70q - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 540.00, 649.00, 0, 5, 1),
  (10, 'LAP-010', 'Apple Mac mini M2 8GB', 1, 10, 'Apple Mac mini M2 8GB - Enterprise-grade hardware item in Laptops & Computers.', 'pcs', 560.00, 669.00, 0, 4, 1),
  (11, 'ACC-001', 'Logitech MX Master 3S Mouse', 2, 11, 'Logitech MX Master 3S Mouse - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 74.00, 99.00, 0, 12, 1),
  (12, 'ACC-002', 'Logitech K380 Wireless Keyboard', 2, 12, 'Logitech K380 Wireless Keyboard - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 28.00, 39.00, 0, 15, 1),
  (13, 'ACC-003', 'Keychron K2 Mechanical Keyboard', 2, 13, 'Keychron K2 Mechanical Keyboard - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 65.00, 89.00, 0, 10, 1),
  (14, 'ACC-004', 'Logitech C920s HD Webcam', 2, 14, 'Logitech C920s HD Webcam - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 52.00, 72.00, 0, 12, 1),
  (15, 'ACC-005', 'Anker 7-in-1 USB-C Hub', 2, 15, 'Anker 7-in-1 USB-C Hub - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 26.00, 38.00, 0, 18, 1),
  (16, 'ACC-006', 'Dell WD19S Docking Station', 2, 16, 'Dell WD19S Docking Station - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 165.00, 215.00, 0, 8, 1),
  (17, 'ACC-007', 'Razer DeathAdder V3 Mouse', 2, 17, 'Razer DeathAdder V3 Mouse - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 55.00, 74.00, 0, 10, 1),
  (18, 'ACC-008', 'UGREEN Laptop Stand Aluminum', 2, 18, 'UGREEN Laptop Stand Aluminum - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 18.00, 28.00, 0, 20, 1),
  (19, 'ACC-009', 'HDMI 2.1 Braided Cable 2m', 2, 19, 'HDMI 2.1 Braided Cable 2m - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 7.50, 13.00, 0, 25, 1),
  (20, 'ACC-010', 'USB-C to DisplayPort Cable 1.8m', 2, 20, 'USB-C to DisplayPort Cable 1.8m - Enterprise-grade hardware item in Computer Accessories.', 'pcs', 11.00, 18.50, 0, 20, 1),
  (21, 'NET-001', 'TP-Link Archer AX55 WiFi 6', 3, 1, 'TP-Link Archer AX55 WiFi 6 - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 72.00, 96.00, 0, 10, 1),
  (22, 'NET-002', 'Ubiquiti UniFi U6+ AP', 3, 2, 'Ubiquiti UniFi U6+ AP - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 112.00, 145.00, 0, 8, 1),
  (23, 'NET-003', 'MikroTik hEX RB750Gr3 Router', 3, 3, 'MikroTik hEX RB750Gr3 Router - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 54.00, 72.00, 0, 10, 1),
  (24, 'NET-004', 'Cisco CBS110 8-Port Switch', 3, 4, 'Cisco CBS110 8-Port Switch - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 62.00, 84.00, 0, 8, 1),
  (25, 'NET-005', 'TP-Link TL-SG1024 24-Port Switch', 3, 5, 'TP-Link TL-SG1024 24-Port Switch - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 92.00, 124.00, 0, 6, 1),
  (26, 'NET-006', 'Cat6 UTP Patch Cable 3m', 3, 6, 'Cat6 UTP Patch Cable 3m - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 2.80, 5.50, 0, 40, 1),
  (27, 'NET-007', 'Cat6 Ethernet Drum 305m', 3, 7, 'Cat6 Ethernet Drum 305m - Enterprise-grade hardware item in Networking Equipment.', 'box', 78.00, 108.00, 0, 6, 1),
  (28, 'NET-008', 'TP-Link Deco X20 Mesh 2-Pack', 3, 8, 'TP-Link Deco X20 Mesh 2-Pack - Enterprise-grade hardware item in Networking Equipment.', 'set', 122.00, 159.00, 0, 6, 1),
  (29, 'NET-009', 'RJ45 Modular Plug Pack 100', 3, 9, 'RJ45 Modular Plug Pack 100 - Enterprise-grade hardware item in Networking Equipment.', 'pack', 5.50, 9.50, 0, 25, 1),
  (30, 'NET-010', 'SFP+ 10G Fiber Transceiver', 3, 10, 'SFP+ 10G Fiber Transceiver - Enterprise-grade hardware item in Networking Equipment.', 'pcs', 28.00, 42.00, 0, 10, 1),
  (31, 'STR-001', 'Samsung 980 Pro 1TB NVMe', 4, 11, 'Samsung 980 Pro 1TB NVMe - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 78.00, 105.00, 0, 12, 1),
  (32, 'STR-002', 'WD Black SN850X 2TB NVMe', 4, 12, 'WD Black SN850X 2TB NVMe - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 138.00, 179.00, 0, 8, 1),
  (33, 'STR-003', 'Crucial MX500 500GB SATA SSD', 4, 13, 'Crucial MX500 500GB SATA SSD - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 36.00, 49.00, 0, 15, 1),
  (34, 'STR-004', 'Seagate Barracuda 2TB HDD', 4, 14, 'Seagate Barracuda 2TB HDD - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 48.00, 64.00, 0, 12, 1),
  (35, 'STR-005', 'WD My Passport 2TB External', 4, 15, 'WD My Passport 2TB External - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 66.00, 88.00, 0, 10, 1),
  (36, 'STR-006', 'Corsair Vengeance 16GB DDR4', 4, 16, 'Corsair Vengeance 16GB DDR4 - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 34.00, 47.00, 0, 16, 1),
  (37, 'STR-007', 'Kingston Fury 16GB DDR5', 4, 17, 'Kingston Fury 16GB DDR5 - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 48.00, 65.00, 0, 14, 1),
  (38, 'STR-008', 'SanDisk Ultra 128GB USB 3.0', 4, 18, 'SanDisk Ultra 128GB USB 3.0 - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 9.50, 15.00, 0, 30, 1),
  (39, 'STR-009', 'Samsung T7 Shield 1TB SSD', 4, 19, 'Samsung T7 Shield 1TB SSD - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 86.00, 114.00, 0, 10, 1),
  (40, 'STR-010', 'Synology DS224+ 2-Bay NAS', 4, 20, 'Synology DS224+ 2-Bay NAS - Enterprise-grade hardware item in Storage & Memory.', 'pcs', 285.00, 349.00, 0, 4, 1),
  (41, 'MON-001', 'Dell P2422H 24in IPS Monitor', 5, 1, 'Dell P2422H 24in IPS Monitor - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 158.00, 199.00, 0, 8, 1),
  (42, 'MON-002', 'LG 27UP650 27in 4K IPS', 5, 2, 'LG 27UP650 27in 4K IPS - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 268.00, 329.00, 0, 5, 1),
  (43, 'MON-003', 'ASUS ProArt PA278QV 27in', 5, 3, 'ASUS ProArt PA278QV 27in - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 242.00, 299.00, 0, 5, 1),
  (44, 'MON-004', 'BenQ GW2480 24in FHD IPS', 5, 4, 'BenQ GW2480 24in FHD IPS - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 112.00, 142.00, 0, 10, 1),
  (45, 'MON-005', 'Samsung ViewFinity 34in UWQHD', 5, 5, 'Samsung ViewFinity 34in UWQHD - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 355.00, 439.00, 0, 4, 1),
  (46, 'MON-006', 'MSI Optix G2412 170Hz 24in', 5, 6, 'MSI Optix G2412 170Hz 24in - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 145.00, 185.00, 0, 7, 1),
  (47, 'MON-007', 'HP E27 G5 27in QHD', 5, 7, 'HP E27 G5 27in QHD - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 232.00, 285.00, 0, 5, 1),
  (48, 'MON-008', 'AOC 22B2H 22in Budget Monitor', 5, 8, 'AOC 22B2H 22in Budget Monitor - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 78.00, 99.00, 0, 12, 1),
  (49, 'MON-009', 'ViewSonic VA2432 24in Frameless', 5, 9, 'ViewSonic VA2432 24in Frameless - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 104.00, 134.00, 0, 8, 1),
  (50, 'MON-010', 'Dual Monitor Gas Spring Arm', 5, 10, 'Dual Monitor Gas Spring Arm - Enterprise-grade hardware item in Monitors & Displays.', 'pcs', 34.00, 52.00, 0, 12, 1),
  (51, 'PRT-001', 'HP LaserJet Pro M404dn', 6, 11, 'HP LaserJet Pro M404dn - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 215.00, 275.00, 0, 5, 1),
  (52, 'PRT-002', 'Brother HL-L2370DW Laser', 6, 12, 'Brother HL-L2370DW Laser - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 132.00, 169.00, 0, 6, 1),
  (53, 'PRT-003', 'Epson EcoTank L3250 MFP', 6, 13, 'Epson EcoTank L3250 MFP - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 158.00, 198.00, 0, 6, 1),
  (54, 'PRT-004', 'Canon imageCLASS MF244dw', 6, 14, 'Canon imageCLASS MF244dw - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 185.00, 232.00, 0, 5, 1),
  (55, 'PRT-005', 'Zebra ZD220 Thermal Label Printer', 6, 15, 'Zebra ZD220 Thermal Label Printer - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 142.00, 184.00, 0, 6, 1),
  (56, 'PRT-006', 'Xprinter XP-Q200 POS Printer', 6, 16, 'Xprinter XP-Q200 POS Printer - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 48.00, 68.00, 0, 10, 1),
  (57, 'PRT-007', 'Honeywell Voyager 1250g Scanner', 6, 17, 'Honeywell Voyager 1250g Scanner - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 62.00, 85.00, 0, 10, 1),
  (58, 'PRT-008', 'Epson WorkForce DS-530 II', 6, 18, 'Epson WorkForce DS-530 II - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 315.00, 389.00, 0, 3, 1),
  (59, 'PRT-009', 'Canon LiDE 300 Flatbed Scanner', 6, 19, 'Canon LiDE 300 Flatbed Scanner - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 54.00, 72.00, 0, 8, 1),
  (60, 'PRT-010', '2D Wireless Barcode Scanner', 6, 20, '2D Wireless Barcode Scanner - Enterprise-grade hardware item in Printers & Scanners.', 'pcs', 32.00, 48.00, 0, 12, 1),
  (61, 'AUD-001', 'Sony WH-1000XM5 Headset', 7, 1, 'Sony WH-1000XM5 Headset - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 275.00, 349.00, 0, 5, 1),
  (62, 'AUD-002', 'Jabra Evolve2 40 USB Headset', 7, 2, 'Jabra Evolve2 40 USB Headset - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 98.00, 129.00, 0, 10, 1),
  (63, 'AUD-003', 'Logitech Zone Vibe 100', 7, 3, 'Logitech Zone Vibe 100 - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 68.00, 92.00, 0, 10, 1),
  (64, 'AUD-004', 'Blue Yeti USB Microphone', 7, 4, 'Blue Yeti USB Microphone - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 86.00, 118.00, 0, 8, 1),
  (65, 'AUD-005', 'Jabra Speak 510 Speakerphone', 7, 5, 'Jabra Speak 510 Speakerphone - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 104.00, 138.00, 0, 7, 1),
  (66, 'AUD-006', 'HyperX Cloud II Headset', 7, 6, 'HyperX Cloud II Headset - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 58.00, 79.00, 0, 10, 1),
  (67, 'AUD-007', 'Edifier R1280T Studio Speakers', 7, 7, 'Edifier R1280T Studio Speakers - Enterprise-grade hardware item in Audio & Peripherals.', 'set', 82.00, 112.00, 0, 6, 1),
  (68, 'AUD-008', 'Fifine K669B Condenser Mic', 7, 8, 'Fifine K669B Condenser Mic - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 24.00, 36.00, 0, 14, 1),
  (69, 'AUD-009', 'Anker PowerConf S330', 7, 9, 'Anker PowerConf S330 - Enterprise-grade hardware item in Audio & Peripherals.', 'pcs', 52.00, 74.00, 0, 8, 1),
  (70, 'AUD-010', 'Creative Pebble 2.0 Speakers', 7, 10, 'Creative Pebble 2.0 Speakers - Enterprise-grade hardware item in Audio & Peripherals.', 'set', 16.00, 25.00, 0, 15, 1),
  (71, 'PWR-001', 'APC Back-UPS 650VA', 8, 11, 'APC Back-UPS 650VA - Enterprise-grade hardware item in Power & UPS.', 'pcs', 58.00, 78.00, 0, 10, 1),
  (72, 'PWR-002', 'APC Back-UPS Pro 1500VA', 8, 12, 'APC Back-UPS Pro 1500VA - Enterprise-grade hardware item in Power & UPS.', 'pcs', 195.00, 249.00, 0, 5, 1),
  (73, 'PWR-003', 'Kstar 1200VA Line-Interactive UPS', 8, 13, 'Kstar 1200VA Line-Interactive UPS - Enterprise-grade hardware item in Power & UPS.', 'pcs', 74.00, 98.00, 0, 8, 1),
  (74, 'PWR-004', 'Belkin 6-Outlet Surge Protector', 8, 14, 'Belkin 6-Outlet Surge Protector - Enterprise-grade hardware item in Power & UPS.', 'pcs', 14.00, 22.00, 0, 20, 1),
  (75, 'PWR-005', 'Anker 65W GaN USB-C Charger', 8, 15, 'Anker 65W GaN USB-C Charger - Enterprise-grade hardware item in Power & UPS.', 'pcs', 28.00, 42.00, 0, 18, 1),
  (76, 'PWR-006', 'Baseus 100W GaN Wall Charger', 8, 16, 'Baseus 100W GaN Wall Charger - Enterprise-grade hardware item in Power & UPS.', 'pcs', 38.00, 56.00, 0, 14, 1),
  (77, 'PWR-007', 'Anker PowerCore 20000mAh', 8, 17, 'Anker PowerCore 20000mAh - Enterprise-grade hardware item in Power & UPS.', 'pcs', 32.00, 46.00, 0, 15, 1),
  (78, 'PWR-008', 'Mini DC UPS for WiFi Router', 8, 18, 'Mini DC UPS for WiFi Router - Enterprise-grade hardware item in Power & UPS.', 'pcs', 22.00, 34.00, 0, 18, 1),
  (79, 'PWR-009', 'Heavy Duty Power Strip 8-Port', 8, 19, 'Heavy Duty Power Strip 8-Port - Enterprise-grade hardware item in Power & UPS.', 'pcs', 18.00, 27.00, 0, 20, 1),
  (80, 'PWR-010', 'Dell 65W USB-C Laptop Adapter', 8, 20, 'Dell 65W USB-C Laptop Adapter - Enterprise-grade hardware item in Power & UPS.', 'pcs', 29.00, 44.00, 0, 15, 1),
  (81, 'MOB-001', 'Samsung Galaxy Tab S9 FE', 9, 1, 'Samsung Galaxy Tab S9 FE - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 365.00, 449.00, 0, 5, 1),
  (82, 'MOB-002', 'Apple iPad 10th Gen 64GB', 9, 2, 'Apple iPad 10th Gen 64GB - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 345.00, 419.00, 0, 5, 1),
  (83, 'MOB-003', 'Xiaomi Pad 6 256GB', 9, 3, 'Xiaomi Pad 6 256GB - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 275.00, 339.00, 0, 6, 1),
  (84, 'MOB-004', 'Samsung Galaxy A55 5G', 9, 4, 'Samsung Galaxy A55 5G - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 315.00, 385.00, 0, 6, 1),
  (85, 'MOB-005', 'Google Pixel 8a 128GB', 9, 5, 'Google Pixel 8a 128GB - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 415.00, 495.00, 0, 4, 1),
  (86, 'MOB-006', 'OnePlus Nord CE 4', 9, 6, 'OnePlus Nord CE 4 - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 245.00, 299.00, 0, 6, 1),
  (87, 'MOB-007', 'Apple Pencil USB-C', 9, 7, 'Apple Pencil USB-C - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 64.00, 82.00, 0, 10, 1),
  (88, 'MOB-008', 'Wacom One Pen Tablet', 9, 8, 'Wacom One Pen Tablet - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 46.00, 64.00, 0, 8, 1),
  (89, 'MOB-009', 'Lenovo Tab M11 128GB', 9, 9, 'Lenovo Tab M11 128GB - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 162.00, 205.00, 0, 7, 1),
  (90, 'MOB-010', 'Rugged Barcode Tablet 8in', 9, 10, 'Rugged Barcode Tablet 8in - Enterprise-grade hardware item in Smartphones & Tablets.', 'pcs', 295.00, 365.00, 0, 4, 1),
  (91, 'OFF-001', 'HP 58A Black Toner Cartridge', 10, 11, 'HP 58A Black Toner Cartridge - Enterprise-grade hardware item in Office Supplies.', 'pcs', 78.00, 102.00, 0, 10, 1),
  (92, 'OFF-002', 'Brother TN-760 High-Yield Toner', 10, 12, 'Brother TN-760 High-Yield Toner - Enterprise-grade hardware item in Office Supplies.', 'pcs', 52.00, 71.00, 0, 12, 1),
  (93, 'OFF-003', 'Epson 003 Ink Bottle Set', 10, 13, 'Epson 003 Ink Bottle Set - Enterprise-grade hardware item in Office Supplies.', 'set', 18.00, 27.00, 0, 18, 1),
  (94, 'OFF-004', '80mm Thermal Receipt Roll Pack 10', 10, 14, '80mm Thermal Receipt Roll Pack 10 - Enterprise-grade hardware item in Office Supplies.', 'pack', 9.50, 15.00, 0, 30, 1),
  (95, 'OFF-005', '4x6 Shipping Label Roll 500', 10, 15, '4x6 Shipping Label Roll 500 - Enterprise-grade hardware item in Office Supplies.', 'roll', 6.50, 11.00, 0, 30, 1),
  (96, 'OFF-006', 'A4 Copier Paper 80gsm Ream', 10, 16, 'A4 Copier Paper 80gsm Ream - Enterprise-grade hardware item in Office Supplies.', 'ream', 4.20, 6.20, 0, 40, 1),
  (97, 'OFF-007', 'Velcro Cable Ties Pack 50', 10, 17, 'Velcro Cable Ties Pack 50 - Enterprise-grade hardware item in Office Supplies.', 'pack', 4.80, 8.50, 0, 25, 1),
  (98, 'OFF-008', 'Screen Cleaning Kit 200ml', 10, 18, 'Screen Cleaning Kit 200ml - Enterprise-grade hardware item in Office Supplies.', 'pcs', 3.50, 6.50, 0, 25, 1),
  (99, 'OFF-009', 'Under-Desk Cable Tray Metal', 10, 19, 'Under-Desk Cable Tray Metal - Enterprise-grade hardware item in Office Supplies.', 'pcs', 14.00, 22.00, 0, 15, 1),
  (100, 'OFF-010', 'Compressed Air Duster Can 400ml', 10, 20, 'Compressed Air Duster Can 400ml - Enterprise-grade hardware item in Office Supplies.', 'pcs', 4.50, 7.50, 0, 25, 1);

-- 5. Customers (50)
INSERT INTO customers (customer_id, full_name, email, phone, address, city) VALUES
  (1, 'Ahsan Rahman', NULL, '+880-1812-200001', 'House 10, Road 1, Dhaka', 'Dhaka'),
  (2, 'Nabila Ahmed', 'nabila.ahmed.2@example.com', '+880-1812-200002', 'House 11, Road 2, Chattogram', 'Chattogram'),
  (3, 'Fahim Akter', 'fahim.akter.3@example.com', '+880-1812-200003', 'House 12, Road 3, Sylhet', 'Sylhet'),
  (4, 'Sumaiya Begum', 'sumaiya.begum.4@example.com', '+880-1812-200004', 'House 13, Road 4, Rajshahi', 'Rajshahi'),
  (5, 'Shafiq Alam', 'shafiq.alam.5@example.com', '+880-1812-200005', 'House 14, Road 5, Khulna', 'Khulna'),
  (6, 'Rima Rahman', 'rima.rahman.6@example.com', '+880-1812-200006', 'House 15, Road 6, Gazipur', 'Gazipur'),
  (7, 'Towhid Ahmed', 'towhid.ahmed.7@example.com', '+880-1812-200007', 'House 16, Road 7, Narayanganj', 'Narayanganj'),
  (8, 'Ishrat Akter', NULL, '+880-1812-200008', 'House 17, Road 8, Cumilla', 'Cumilla'),
  (9, 'Siam Begum', 'siam.begum.9@example.com', '+880-1812-200009', 'House 18, Road 9, Dhaka', 'Dhaka'),
  (10, 'Tania Alam', 'tania.alam.10@example.com', '+880-1812-200010', 'House 19, Road 10, Chattogram', 'Chattogram'),
  (11, 'Nafis Rahman', 'nafis.rahman.11@example.com', '+880-1812-200011', 'House 20, Road 11, Sylhet', 'Sylhet'),
  (12, 'Sadia Ahmed', 'sadia.ahmed.12@example.com', '+880-1812-200012', 'House 21, Road 12, Rajshahi', 'Rajshahi'),
  (13, 'Jubayer Akter', 'jubayer.akter.13@example.com', '+880-1812-200013', 'House 22, Road 13, Khulna', 'Khulna'),
  (14, 'Farzana Begum', 'farzana.begum.14@example.com', '+880-1812-200014', 'House 23, Road 14, Gazipur', 'Gazipur'),
  (15, 'Rohan Alam', NULL, '+880-1812-200015', 'House 24, Road 15, Narayanganj', 'Narayanganj'),
  (16, 'Mim Rahman', 'mim.rahman.16@example.com', '+880-1812-200016', 'House 25, Road 16, Cumilla', 'Cumilla'),
  (17, 'Zahin Ahmed', 'zahin.ahmed.17@example.com', '+880-1812-200017', 'House 26, Road 17, Dhaka', 'Dhaka'),
  (18, 'Puja Akter', 'puja.akter.18@example.com', '+880-1812-200018', 'House 27, Road 18, Chattogram', 'Chattogram'),
  (19, 'Ariful Begum', 'ariful.begum.19@example.com', '+880-1812-200019', 'House 28, Road 1, Sylhet', 'Sylhet'),
  (20, 'Maliha Alam', 'maliha.alam.20@example.com', '+880-1812-200020', 'House 29, Road 2, Rajshahi', 'Rajshahi'),
  (21, 'Hasib Rahman', 'hasib.rahman.21@example.com', '+880-1812-200021', 'House 30, Road 3, Khulna', 'Khulna'),
  (22, 'Nusrat Ahmed', NULL, '+880-1812-200022', 'House 31, Road 4, Gazipur', 'Gazipur'),
  (23, 'Adnan Akter', 'adnan.akter.23@example.com', '+880-1812-200023', 'House 32, Road 5, Narayanganj', 'Narayanganj'),
  (24, 'Samira Begum', 'samira.begum.24@example.com', '+880-1812-200024', 'House 33, Road 6, Cumilla', 'Cumilla'),
  (25, 'Mizan Alam', 'mizan.alam.25@example.com', '+880-1812-200025', 'House 34, Road 7, Dhaka', 'Dhaka'),
  (26, 'Ahsan Islam', 'ahsan.islam.26@example.com', '+880-1812-200026', 'House 35, Road 8, Chattogram', 'Chattogram'),
  (27, 'Nabila Khan', 'nabila.khan.27@example.com', '+880-1812-200027', 'House 36, Road 9, Sylhet', 'Sylhet'),
  (28, 'Fahim Sarkar', 'fahim.sarkar.28@example.com', '+880-1812-200028', 'House 37, Road 10, Rajshahi', 'Rajshahi'),
  (29, 'Sumaiya Haque', NULL, '+880-1812-200029', 'House 38, Road 11, Khulna', 'Khulna'),
  (30, 'Shafiq Siddiqui', 'shafiq.siddiqui.30@example.com', '+880-1812-200030', 'House 39, Road 12, Gazipur', 'Gazipur'),
  (31, 'Rima Islam', 'rima.islam.31@example.com', '+880-1812-200031', 'House 40, Road 13, Narayanganj', 'Narayanganj'),
  (32, 'Towhid Khan', 'towhid.khan.32@example.com', '+880-1812-200032', 'House 41, Road 14, Cumilla', 'Cumilla'),
  (33, 'Ishrat Sarkar', 'ishrat.sarkar.33@example.com', '+880-1812-200033', 'House 42, Road 15, Dhaka', 'Dhaka'),
  (34, 'Siam Haque', 'siam.haque.34@example.com', '+880-1812-200034', 'House 43, Road 16, Chattogram', 'Chattogram'),
  (35, 'Tania Siddiqui', 'tania.siddiqui.35@example.com', '+880-1812-200035', 'House 44, Road 17, Sylhet', 'Sylhet'),
  (36, 'Nafis Islam', NULL, '+880-1812-200036', 'House 45, Road 18, Rajshahi', 'Rajshahi'),
  (37, 'Sadia Khan', 'sadia.khan.37@example.com', '+880-1812-200037', 'House 46, Road 1, Khulna', 'Khulna'),
  (38, 'Jubayer Sarkar', 'jubayer.sarkar.38@example.com', '+880-1812-200038', 'House 47, Road 2, Gazipur', 'Gazipur'),
  (39, 'Farzana Haque', 'farzana.haque.39@example.com', '+880-1812-200039', 'House 48, Road 3, Narayanganj', 'Narayanganj'),
  (40, 'Rohan Siddiqui', 'rohan.siddiqui.40@example.com', '+880-1812-200040', 'House 49, Road 4, Cumilla', 'Cumilla'),
  (41, 'Mim Islam', 'mim.islam.41@example.com', '+880-1812-200041', 'House 50, Road 5, Dhaka', 'Dhaka'),
  (42, 'Zahin Khan', 'zahin.khan.42@example.com', '+880-1812-200042', 'House 51, Road 6, Chattogram', 'Chattogram'),
  (43, 'Puja Sarkar', NULL, '+880-1812-200043', 'House 52, Road 7, Sylhet', 'Sylhet'),
  (44, 'Ariful Haque', 'ariful.haque.44@example.com', '+880-1812-200044', 'House 53, Road 8, Rajshahi', 'Rajshahi'),
  (45, 'Maliha Siddiqui', 'maliha.siddiqui.45@example.com', '+880-1812-200045', 'House 54, Road 9, Khulna', 'Khulna'),
  (46, 'Hasib Islam', 'hasib.islam.46@example.com', '+880-1812-200046', 'House 55, Road 10, Gazipur', 'Gazipur'),
  (47, 'Nusrat Khan', 'nusrat.khan.47@example.com', '+880-1812-200047', 'House 56, Road 11, Narayanganj', 'Narayanganj'),
  (48, 'Adnan Sarkar', 'adnan.sarkar.48@example.com', '+880-1812-200048', 'House 57, Road 12, Cumilla', 'Cumilla'),
  (49, 'Samira Haque', 'samira.haque.49@example.com', '+880-1812-200049', 'House 58, Road 13, Dhaka', 'Dhaka'),
  (50, 'Mizan Siddiqui', NULL, '+880-1812-200050', 'House 59, Road 14, Chattogram', 'Chattogram');

-- 6. Purchases (100) & Sales (200) in chronological order
-- Note: Triggers automatically maintain products.stock_qty and stock_movements.
START TRANSACTION;
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (1, 'PO-2026-0001', 5, 4, '2026-01-02 15:20:00', 'COMPLETED', 24505.95, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (1, 1, 21, 799.80), (1, 38, 36, 9.30), (1, 41, 40, 165.19), (1, 60, 25, 30.71);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (2, 'PO-2026-0002', 3, 4, '2026-01-03 15:14:00', 'COMPLETED', 51127.61, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (2, 8, 45, 666.27), (2, 37, 30, 45.88), (2, 42, 41, 264.34), (2, 61, 34, 262.68);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (3, 'PO-2026-0003', 14, 2, '2026-01-04 12:11:00', 'COMPLETED', 8431.92, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (3, 28, 43, 119.25), (3, 44, 27, 109.17), (3, 94, 18, 9.31), (3, 100, 42, 4.50);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (4, 'PO-2026-0004', 1, 1, '2026-01-05 11:20:00', 'COMPLETED', 5842.05, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (4, 11, 25, 71.67), (4, 20, 20, 10.47), (4, 64, 26, 84.35), (4, 76, 44, 37.45);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (5, 'PO-2026-0005', 6, 1, '2026-01-06 15:10:00', 'COMPLETED', 15533.03, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (5, 19, 40, 7.41), (5, 24, 35, 61.66), (5, 81, 37, 348.43), (5, 96, 43, 4.34);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (6, 'PO-2026-0006', 14, 3, '2026-01-07 14:19:00', 'COMPLETED', 75197.01, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (6, 2, 45, 725.45), (6, 5, 29, 844.50), (6, 7, 29, 593.74), (6, 80, 28, 30.10);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (7, 'PO-2026-0007', 10, 2, '2026-01-08 13:47:00', 'COMPLETED', 9689.80, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (7, 46, 27, 142.57), (7, 68, 36, 24.94), (7, 69, 33, 51.69), (7, 89, 20, 161.84);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (8, 'PO-2026-0008', 15, 5, '2026-01-09 13:58:00', 'COMPLETED', 3337.57, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (8, 56, 22, 49.22), (8, 74, 27, 13.43), (8, 87, 28, 61.61), (8, 97, 36, 4.64);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (9, 'PO-2026-0009', 12, 1, '2026-01-10 10:10:00', 'COMPLETED', 24999.81, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (9, 10, 33, 573.49), (9, 23, 30, 55.03), (9, 25, 45, 87.53), (9, 78, 21, 23.09);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (10, 'PO-2026-0010', 14, 4, '2026-01-11 11:52:00', 'COMPLETED', 35221.52, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (10, 4, 32, 988.22), (10, 12, 22, 27.88), (10, 17, 45, 57.58), (10, 18, 22, 17.91);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (11, 'PO-2026-0011', 20, 4, '2026-01-12 15:06:00', 'COMPLETED', 24425.54, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (11, 32, 34, 134.30), (11, 54, 18, 180.38), (11, 82, 35, 333.46), (11, 86, 20, 247.07);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (12, 'PO-2026-0012', 11, 3, '2026-01-13 13:14:00', 'COMPLETED', 33933.29, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (12, 6, 20, 533.83), (12, 47, 37, 240.85), (12, 51, 43, 207.48), (12, 55, 40, 135.59);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (13, 'PO-2026-0013', 13, 1, '2026-01-14 10:59:00', 'COMPLETED', 13370.34, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (13, 39, 19, 83.88), (13, 65, 35, 102.63), (13, 67, 21, 81.41), (13, 83, 24, 269.79);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (14, 'PO-2026-0014', 2, 3, '2026-01-15 10:12:00', 'COMPLETED', 10331.39, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (14, 14, 35, 51.30), (14, 21, 45, 70.68), (14, 49, 39, 101.79), (14, 73, 19, 72.92);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (15, 'PO-2026-0015', 2, 5, '2026-01-16 15:58:00', 'COMPLETED', 11017.68, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (15, 71, 42, 58.55), (15, 72, 36, 195.80), (15, 77, 42, 32.88), (15, 95, 19, 6.78);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (16, 'PO-2026-0016', 20, 1, '2026-01-17 09:26:00', 'COMPLETED', 7504.40, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (16, 27, 18, 79.92), (16, 35, 43, 63.20), (16, 57, 42, 62.52), (16, 93, 40, 18.06);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (17, 'PO-2026-0017', 8, 3, '2026-01-18 13:41:00', 'COMPLETED', 40967.08, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (17, 3, 33, 763.74), (17, 45, 38, 337.90), (17, 62, 22, 93.89), (17, 88, 18, 47.66);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (18, 'PO-2026-0018', 6, 2, '2026-01-19 15:59:00', 'COMPLETED', 11546.31, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (18, 63, 40, 66.75), (18, 66, 25, 58.17), (18, 90, 24, 303.32), (18, 98, 42, 3.39);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (19, 'PO-2026-0019', 17, 2, '2026-01-20 10:08:00', 'COMPLETED', 27260.61, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (19, 22, 18, 112.96), (19, 43, 36, 244.66), (19, 58, 45, 315.80), (19, 59, 39, 56.63);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (20, 'PO-2026-0020', 11, 5, '2026-01-21 12:37:00', 'COMPLETED', 3990.86, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (20, 15, 27, 25.83), (20, 26, 43, 2.67), (20, 34, 31, 46.70), (20, 92, 34, 50.91);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (21, 'PO-2026-0021', 8, 1, '2026-01-22 14:05:00', 'COMPLETED', 3115.52, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (21, 30, 40, 27.08), (21, 50, 21, 35.34), (21, 70, 35, 15.34), (21, 79, 44, 17.12);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (22, 'PO-2026-0022', 5, 2, '2026-01-23 10:49:00', 'COMPLETED', 32229.30, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (22, 31, 45, 76.57), (22, 40, 45, 279.05), (22, 52, 45, 138.02), (22, 84, 33, 303.50);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (23, 'PO-2026-0023', 3, 5, '2026-01-24 09:25:00', 'COMPLETED', 16929.38, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (23, 13, 27, 63.78), (23, 33, 30, 36.36), (23, 53, 33, 159.76), (23, 85, 22, 402.02);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (24, 'PO-2026-0024', 2, 5, '2026-01-25 10:45:00', 'COMPLETED', 3624.65, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (24, 29, 36, 5.61), (24, 36, 43, 34.16), (24, 48, 20, 81.05), (24, 99, 23, 14.47);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (25, 'PO-2026-0025', 2, 4, '2026-01-26 14:05:00', 'COMPLETED', 28438.79, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (25, 9, 33, 553.59), (25, 16, 44, 165.38), (25, 75, 34, 28.84), (25, 91, 24, 79.71);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (1, 'INV-2026-0001', 14, 4, '2026-01-31 09:14:00', 'BANK_TRANSFER', 'COMPLETED', 2419.47, 0.00, 120.97, 2540.44, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (1, 8, 3, 806.49);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (90, 'PO-2026-0090', 3, 1, '2026-02-02 13:48:00', 'COMPLETED', 2277.62, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (90, 49, 20, 100.09), (90, 70, 12, 15.80), (90, 99, 6, 14.37);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (56, 'PO-2026-0056', 7, 1, '2026-02-02 14:03:00', 'COMPLETED', 2046.18, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (56, 74, 20, 13.55), (56, 89, 11, 161.38);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (2, 'INV-2026-0002', 17, 2, '2026-02-02 16:31:00', 'BANK_TRANSFER', 'COMPLETED', 2240.10, 0.00, 112.01, 2352.11, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (2, 7, 3, 746.70);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (3, 'INV-2026-0003', 7, 1, '2026-02-03 13:04:00', 'CARD', 'COMPLETED', 1390.48, 69.52, 0.00, 1320.96, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (3, 14, 2, 72.22), (3, 51, 2, 279.50), (3, 57, 8, 85.88);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (51, 'PO-2026-0051', 5, 1, '2026-02-04 14:44:00', 'COMPLETED', 16179.58, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (51, 9, 17, 556.57), (51, 13, 11, 64.26), (51, 45, 17, 343.94), (51, 94, 17, 9.65);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (80, 'PO-2026-0080', 18, 4, '2026-02-05 10:40:00', 'COMPLETED', 5061.62, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (80, 10, 6, 549.37), (80, 34, 6, 47.77), (80, 39, 8, 86.41), (80, 56, 15, 49.64), (80, 100, 10, 4.29);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (4, 'INV-2026-0004', 2, 1, '2026-02-10 10:12:00', 'CARD', 'COMPLETED', 3889.59, 311.17, 178.92, 3757.34, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (4, 1, 4, 925.78), (4, 70, 3, 25.69), (4, 74, 5, 21.88);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (70, 'PO-2026-0070', 8, 2, '2026-02-10 11:41:00', 'COMPLETED', 7518.62, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (70, 82, 22, 338.99), (70, 98, 18, 3.38);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (42, 'PO-2026-0042', 2, 3, '2026-02-10 12:22:00', 'COMPLETED', 10036.48, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (42, 35, 16, 66.05), (42, 55, 22, 136.54), (42, 90, 20, 298.79);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (68, 'PO-2026-0068', 7, 3, '2026-02-12 11:51:00', 'COMPLETED', 7725.43, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (68, 33, 14, 36.45), (68, 45, 19, 351.63), (68, 66, 8, 57.79), (68, 100, 16, 4.49);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (5, 'INV-2026-0005', 33, 1, '2026-02-12 16:41:00', 'MOBILE_BANKING', 'COMPLETED', 914.88, 73.19, 42.08, 883.77, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (5, 14, 10, 72.27), (5, 73, 2, 96.09);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (6, 'INV-2026-0006', 22, 5, '2026-02-13 16:32:00', 'CASH', 'COMPLETED', 5147.08, 257.35, 244.49, 5134.22, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (6, 4, 2, 1178.89), (6, 42, 5, 331.45), (6, 54, 5, 226.41);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (75, 'PO-2026-0075', 10, 4, '2026-02-14 09:34:00', 'COMPLETED', 6982.32, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (75, 6, 7, 544.27), (75, 14, 20, 53.84), (75, 19, 13, 7.22), (75, 44, 8, 106.51), (75, 71, 19, 60.51);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (7, 'INV-2026-0007', 5, 4, '2026-02-16 09:21:00', 'CASH', 'COMPLETED', 80.04, 4.00, 0.00, 76.04, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (7, 94, 2, 15.30), (7, 96, 8, 6.18);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (8, 'INV-2026-0008', 3, 3, '2026-02-16 10:53:00', 'BANK_TRANSFER', 'COMPLETED', 2157.76, 0.00, 107.89, 2265.65, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (8, 33, 6, 48.96), (8, 52, 5, 165.47), (8, 61, 3, 345.55);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (9, 'INV-2026-0009', NULL, 2, '2026-02-17 19:52:00', 'CASH', 'COMPLETED', 2364.86, 0.00, 118.24, 2483.10, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (9, 42, 4, 320.08), (9, 88, 6, 64.14), (9, 92, 10, 69.97);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (10, 'INV-2026-0010', 19, 1, '2026-02-19 09:28:00', 'CARD', 'COMPLETED', 1761.70, 140.94, 81.04, 1701.80, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (10, 15, 7, 38.97), (10, 83, 4, 346.91), (10, 91, 1, 101.27);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (88, 'PO-2026-0088', 18, 3, '2026-02-19 15:54:00', 'COMPLETED', 5190.35, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (88, 32, 16, 139.66), (88, 38, 20, 9.77), (88, 42, 9, 259.59), (88, 63, 6, 70.68);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (11, 'INV-2026-0011', 5, 5, '2026-02-19 16:29:00', 'CARD', 'COMPLETED', 1412.76, 0.00, 70.64, 1483.40, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (11, 14, 6, 70.45), (11, 52, 6, 165.01);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (12, 'INV-2026-0012', 42, 5, '2026-02-20 17:54:00', 'CARD', 'COMPLETED', 1458.26, 0.00, 0.00, 1458.26, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (12, 41, 7, 193.28), (12, 68, 3, 35.10);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (45, 'PO-2026-0045', 19, 5, '2026-02-21 11:23:00', 'COMPLETED', 1415.94, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (45, 12, 17, 28.54), (45, 37, 19, 46.00), (45, 97, 12, 4.73);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (13, 'INV-2026-0013', 11, 3, '2026-02-21 11:40:00', 'CASH', 'COMPLETED', 2272.63, 0.00, 113.63, 2386.26, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (13, 39, 5, 116.44), (13, 47, 5, 290.42), (13, 78, 5, 34.67), (13, 95, 6, 10.83);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (14, 'INV-2026-0014', 11, 3, '2026-02-22 11:43:00', 'CARD', 'COMPLETED', 1609.54, 128.76, 74.04, 1554.82, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (14, 17, 7, 73.18), (14, 56, 4, 68.73), (14, 91, 8, 102.03), (14, 96, 1, 6.12);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (15, 'INV-2026-0015', 34, 4, '2026-02-22 12:45:00', 'CARD', 'COMPLETED', 2551.64, 0.00, 0.00, 2551.64, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (15, 4, 2, 1150.45), (15, 62, 2, 125.37);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (16, 'INV-2026-0016', 5, 1, '2026-02-22 18:26:00', 'MOBILE_BANKING', 'COMPLETED', 1790.84, 0.00, 89.54, 1880.38, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (16, 45, 4, 447.71);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (17, 'INV-2026-0017', 33, 1, '2026-02-25 10:43:00', 'CASH', 'COMPLETED', 2826.76, 0.00, 0.00, 2826.76, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (17, 55, 8, 180.08), (17, 62, 3, 127.04), (17, 85, 2, 502.50);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (18, 'INV-2026-0018', NULL, 3, '2026-02-26 18:59:00', 'CASH', 'COMPLETED', 1044.20, 0.00, 52.21, 1096.41, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (18, 91, 10, 104.42);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (19, 'INV-2026-0019', 30, 5, '2026-02-27 16:44:00', 'CARD', 'COMPLETED', 7273.21, 363.66, 345.48, 7255.03, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (19, 1, 5, 921.75), (19, 6, 3, 639.30), (19, 14, 8, 70.87), (19, 99, 8, 22.45);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (20, 'INV-2026-0020', 35, 3, '2026-02-28 11:06:00', 'MOBILE_BANKING', 'COMPLETED', 104.20, 3.13, 0.00, 101.07, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (20, 91, 1, 104.20);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (48, 'PO-2026-0048', 10, 3, '2026-03-01 11:48:00', 'COMPLETED', 2440.76, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (48, 11, 18, 76.55), (48, 70, 15, 16.59), (48, 71, 7, 56.99), (48, 77, 7, 31.53), (48, 93, 11, 17.67);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (21, 'INV-2026-0021', 38, 3, '2026-03-02 15:45:00', 'CASH', 'COMPLETED', 565.37, 0.00, 0.00, 565.37, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (21, 12, 1, 39.77), (21, 38, 1, 14.55), (21, 64, 4, 118.52), (21, 68, 1, 36.97);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (22, 'INV-2026-0022', 2, 4, '2026-03-06 11:52:00', 'MOBILE_BANKING', 'COMPLETED', 957.11, 28.71, 0.00, 928.40, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (22, 33, 4, 47.78), (22, 72, 3, 255.33);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (33, 'PO-2026-0033', 1, 5, '2026-03-06 16:08:00', 'COMPLETED', 3974.38, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (33, 29, 22, 5.29), (33, 32, 16, 131.65), (33, 71, 15, 56.76), (33, 87, 14, 64.30);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (23, 'INV-2026-0023', NULL, 1, '2026-03-06 16:44:00', 'BANK_TRANSFER', 'COMPLETED', 4156.73, 0.00, 207.84, 4364.57, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (23, 1, 4, 945.03), (23, 78, 9, 33.80), (23, 95, 5, 10.81), (23, 96, 3, 6.12);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (27, 'PO-2026-0027', 9, 3, '2026-03-07 11:34:00', 'COMPLETED', 2343.94, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (27, 43, 9, 231.52), (27, 99, 16, 13.41), (27, 100, 10, 4.57);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (24, 'INV-2026-0024', 15, 5, '2026-03-07 19:10:00', 'CARD', 'COMPLETED', 2040.97, 102.05, 0.00, 1938.92, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (24, 55, 3, 184.90), (24, 72, 5, 252.47), (24, 91, 2, 100.65), (24, 95, 2, 11.31);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (25, 'INV-2026-0025', 24, 4, '2026-03-09 10:11:00', 'BANK_TRANSFER', 'COMPLETED', 201.44, 0.00, 10.07, 211.51, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (25, 91, 2, 100.72);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (26, 'INV-2026-0026', NULL, 1, '2026-03-10 10:14:00', 'CARD', 'COMPLETED', 1137.14, 0.00, 0.00, 1137.14, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (26, 4, 1, 1137.14);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (27, 'INV-2026-0027', 43, 1, '2026-03-11 17:52:00', 'CASH', 'COMPLETED', 4427.37, 0.00, 221.37, 4648.74, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (27, 13, 5, 90.69), (27, 25, 3, 126.40), (27, 55, 8, 186.84), (27, 82, 5, 420.00);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (28, 'INV-2026-0028', 40, 1, '2026-03-12 09:38:00', 'CASH', 'COMPLETED', 3768.80, 113.06, 182.79, 3838.53, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (28, 40, 5, 350.42), (28, 62, 5, 130.24), (28, 65, 10, 136.55);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (29, 'INV-2026-0029', 46, 5, '2026-03-14 09:54:00', 'CASH', 'COMPLETED', 333.49, 10.00, 0.00, 323.49, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (29, 42, 1, 333.49);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (30, 'INV-2026-0030', 9, 2, '2026-03-14 12:23:00', 'CASH', 'COMPLETED', 997.92, 49.90, 0.00, 948.02, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (30, 39, 9, 110.88);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (31, 'INV-2026-0031', 44, 1, '2026-03-16 17:11:00', 'CARD', 'COMPLETED', 1077.04, 86.16, 49.54, 1040.42, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (31, 21, 1, 98.15), (31, 60, 1, 46.98), (31, 83, 2, 343.51), (31, 93, 9, 27.21);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (65, 'PO-2026-0065', 8, 5, '2026-03-18 09:48:00', 'COMPLETED', 14166.78, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (65, 5, 16, 806.46), (65, 63, 18, 70.19);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (32, 'INV-2026-0032', 29, 4, '2026-03-18 13:14:00', 'MOBILE_BANKING', 'COMPLETED', 1869.10, 93.46, 88.78, 1864.42, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (32, 49, 5, 136.42), (32, 64, 10, 118.70);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (33, 'INV-2026-0033', 33, 5, '2026-03-19 13:11:00', 'CASH', 'COMPLETED', 58.20, 1.75, 0.00, 56.45, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (33, 29, 6, 9.70);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (34, 'INV-2026-0034', 41, 5, '2026-03-24 13:07:00', 'MOBILE_BANKING', 'COMPLETED', 335.17, 10.06, 0.00, 325.11, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (34, 42, 1, 335.17);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (35, 'INV-2026-0035', 13, 3, '2026-03-24 14:56:00', 'CASH', 'COMPLETED', 249.52, 19.96, 0.00, 229.56, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (35, 72, 1, 249.52);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (36, 'INV-2026-0036', 46, 3, '2026-03-28 19:59:00', 'MOBILE_BANKING', 'COMPLETED', 2138.52, 64.16, 0.00, 2074.36, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (36, 37, 2, 65.45), (36, 70, 4, 24.56), (36, 72, 5, 253.22), (36, 87, 8, 80.41);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (37, 'INV-2026-0037', 24, 3, '2026-03-31 16:01:00', 'CASH', 'COMPLETED', 1104.48, 0.00, 55.22, 1159.70, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (37, 29, 5, 9.36), (37, 76, 1, 54.56), (37, 85, 2, 501.56);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (38, 'INV-2026-0038', NULL, 5, '2026-04-01 17:23:00', 'CARD', 'COMPLETED', 1040.68, 83.25, 47.87, 1005.30, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (38, 15, 4, 38.47), (38, 35, 10, 88.68);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (39, 'INV-2026-0039', 23, 2, '2026-04-02 15:49:00', 'BANK_TRANSFER', 'COMPLETED', 1962.10, 98.11, 93.20, 1957.19, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (39, 72, 2, 255.50), (39, 86, 5, 290.22);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (40, 'INV-2026-0040', NULL, 2, '2026-04-03 11:55:00', 'CASH', 'COMPLETED', 1368.00, 0.00, 68.40, 1436.40, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (40, 51, 1, 273.96), (40, 52, 5, 165.79), (40, 70, 9, 24.71), (40, 96, 7, 6.10);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (60, 'PO-2026-0060', 15, 2, '2026-04-06 11:56:00', 'COMPLETED', 23570.13, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (60, 1, 12, 753.48), (60, 9, 21, 515.83), (60, 39, 12, 87.82), (60, 52, 13, 137.60), (60, 87, 14, 60.95);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (41, 'INV-2026-0041', 11, 2, '2026-04-08 13:22:00', 'CASH', 'COMPLETED', 1699.65, 135.97, 78.18, 1641.86, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (41, 53, 3, 203.16), (41, 61, 3, 352.35), (41, 95, 3, 11.04);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (42, 'INV-2026-0042', 40, 2, '2026-04-08 19:50:00', 'CARD', 'COMPLETED', 175.10, 5.25, 8.49, 178.34, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (42, 68, 5, 35.02);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (55, 'PO-2026-0055', 8, 2, '2026-04-09 16:09:00', 'COMPLETED', 3352.68, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (55, 15, 18, 26.34), (55, 39, 9, 82.28), (55, 45, 6, 356.34);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (32, 'PO-2026-0032', 9, 2, '2026-04-10 10:11:00', 'COMPLETED', 2359.07, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (32, 18, 19, 17.29), (32, 28, 16, 126.91);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (43, 'INV-2026-0043', 22, 2, '2026-04-10 17:22:00', 'MOBILE_BANKING', 'COMPLETED', 3313.15, 265.05, 152.41, 3200.51, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (43, 35, 10, 85.76), (43, 39, 5, 115.10), (43, 84, 5, 376.01);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (44, 'INV-2026-0044', 15, 2, '2026-04-11 17:59:00', 'BANK_TRANSFER', 'COMPLETED', 59.76, 0.00, 2.99, 62.75, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (44, 100, 8, 7.47);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (45, 'INV-2026-0045', 17, 5, '2026-04-12 10:40:00', 'CARD', 'COMPLETED', 482.12, 38.57, 22.18, 465.73, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (45, 64, 4, 120.53);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (46, 'INV-2026-0046', 33, 4, '2026-04-15 09:15:00', 'CASH', 'COMPLETED', 4239.94, 0.00, 212.00, 4451.94, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (46, 4, 3, 1171.48), (46, 14, 10, 72.55);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (99, 'PO-2026-0099', 14, 3, '2026-04-16 16:24:00', 'COMPLETED', 1502.28, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (99, 27, 6, 77.38), (99, 52, 8, 129.75);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (85, 'PO-2026-0085', 7, 3, '2026-04-17 11:22:00', 'COMPLETED', 2098.25, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (85, 18, 9, 18.41), (85, 55, 14, 138.04);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (47, 'INV-2026-0047', 40, 2, '2026-04-20 16:54:00', 'CARD', 'COMPLETED', 219.80, 0.00, 0.00, 219.80, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (47, 74, 10, 21.98);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (48, 'INV-2026-0048', 43, 5, '2026-04-21 19:29:00', 'CARD', 'COMPLETED', 1436.20, 0.00, 71.81, 1508.01, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (48, 72, 5, 252.39), (48, 78, 5, 34.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (49, 'INV-2026-0049', 23, 2, '2026-04-23 10:28:00', 'CARD', 'COMPLETED', 2091.50, 0.00, 104.58, 2196.08, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (49, 10, 2, 677.36), (49, 31, 6, 102.20), (49, 38, 7, 14.58), (49, 74, 1, 21.52);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (53, 'PO-2026-0053', 4, 3, '2026-04-23 13:12:00', 'COMPLETED', 9931.74, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (53, 8, 8, 716.84), (53, 15, 18, 25.49), (53, 16, 11, 157.80), (53, 25, 20, 93.68), (53, 94, 14, 9.20);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (50, 'INV-2026-0050', 36, 5, '2026-04-23 13:40:00', 'BANK_TRANSFER', 'COMPLETED', 3115.12, 155.76, 147.97, 3107.33, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (50, 25, 5, 120.52), (50, 49, 5, 134.90), (50, 61, 1, 347.53), (50, 85, 3, 496.83);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (51, 'INV-2026-0051', 32, 3, '2026-04-26 13:42:00', 'CASH', 'COMPLETED', 3422.20, 273.78, 157.42, 3305.84, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (51, 7, 1, 714.66), (51, 41, 7, 193.07), (51, 51, 5, 271.21);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (52, 'INV-2026-0052', 3, 3, '2026-04-26 13:42:00', 'CASH', 'COMPLETED', 1789.86, 0.00, 89.49, 1879.35, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (52, 1, 1, 905.19), (52, 31, 6, 106.97), (52, 72, 1, 242.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (53, 'INV-2026-0053', 50, 2, '2026-04-26 13:55:00', 'MOBILE_BANKING', 'COMPLETED', 947.20, 28.42, 45.94, 964.72, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (53, 21, 10, 94.72);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (54, 'INV-2026-0054', 35, 2, '2026-04-27 13:29:00', 'BANK_TRANSFER', 'COMPLETED', 3149.61, 0.00, 157.48, 3307.09, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (54, 3, 2, 921.27), (54, 45, 2, 426.91), (54, 81, 1, 453.25);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (55, 'INV-2026-0055', 27, 1, '2026-04-27 16:34:00', 'BANK_TRANSFER', 'COMPLETED', 1704.36, 0.00, 85.22, 1789.58, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (55, 85, 3, 485.54), (55, 87, 3, 82.58);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (56, 'INV-2026-0056', 5, 1, '2026-04-28 10:52:00', 'CARD', 'COMPLETED', 1362.83, 68.14, 0.00, 1294.69, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (56, 18, 6, 28.63), (56, 54, 5, 238.21);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (57, 'INV-2026-0057', 8, 1, '2026-04-28 15:59:00', 'CASH', 'COMPLETED', 5169.40, 258.47, 245.55, 5156.48, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (57, 3, 5, 886.62), (57, 14, 10, 73.63);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (58, 'INV-2026-0058', 6, 5, '2026-04-30 12:23:00', 'MOBILE_BANKING', 'COMPLETED', 2094.59, 0.00, 0.00, 2094.59, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (58, 15, 7, 37.45), (58, 38, 8, 15.26), (58, 82, 4, 427.59);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (59, 'INV-2026-0059', 31, 3, '2026-04-30 17:51:00', 'CASH', 'COMPLETED', 2465.84, 0.00, 123.29, 2589.13, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (59, 24, 3, 81.94), (59, 43, 5, 303.78), (59, 73, 7, 100.16);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (60, 'INV-2026-0060', 5, 5, '2026-05-01 10:25:00', 'CARD', 'COMPLETED', 2713.01, 0.00, 135.65, 2848.66, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (60, 16, 2, 215.00), (60, 21, 8, 93.36), (60, 51, 5, 281.54), (60, 75, 3, 42.81);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (61, 'INV-2026-0061', NULL, 4, '2026-05-01 10:33:00', 'CASH', 'COMPLETED', 3980.71, 0.00, 0.00, 3980.71, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (61, 7, 5, 708.47), (61, 19, 10, 12.87), (61, 29, 3, 9.64), (61, 51, 1, 280.74);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (62, 'INV-2026-0062', 9, 1, '2026-05-01 13:33:00', 'CASH', 'COMPLETED', 9.41, 0.00, 0.47, 9.88, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (62, 29, 1, 9.41);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (63, 'INV-2026-0063', 37, 4, '2026-05-02 11:30:00', 'CARD', 'COMPLETED', 1588.32, 0.00, 0.00, 1588.32, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (63, 61, 4, 354.61), (63, 64, 1, 117.51), (63, 68, 1, 36.95), (63, 100, 2, 7.71);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (64, 'INV-2026-0064', 40, 4, '2026-05-03 10:40:00', 'CARD', 'COMPLETED', 8742.95, 0.00, 0.00, 8742.95, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (64, 4, 5, 1133.50), (64, 44, 5, 144.13), (64, 60, 10, 47.74), (64, 90, 5, 375.48);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (92, 'PO-2026-0092', 5, 2, '2026-05-03 12:56:00', 'COMPLETED', 5653.71, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (92, 24, 22, 62.89), (92, 46, 11, 141.87), (92, 59, 12, 54.48), (92, 62, 20, 102.79);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (65, 'INV-2026-0065', NULL, 5, '2026-05-04 16:51:00', 'CARD', 'COMPLETED', 37.50, 1.13, 1.82, 38.19, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (65, 96, 6, 6.25);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (77, 'PO-2026-0077', 13, 4, '2026-05-05 17:44:00', 'COMPLETED', 1856.30, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (77, 23, 17, 56.44), (77, 46, 6, 149.47);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (83, 'PO-2026-0083', 11, 4, '2026-05-09 17:00:00', 'COMPLETED', 3682.24, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (83, 45, 10, 363.20), (83, 95, 8, 6.28);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (26, 'PO-2026-0026', 3, 4, '2026-05-09 17:19:00', 'COMPLETED', 21409.64, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (26, 2, 16, 741.48), (26, 5, 11, 816.81), (26, 38, 14, 9.51), (26, 57, 7, 61.13);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (66, 'INV-2026-0066', 17, 2, '2026-05-11 11:41:00', 'CARD', 'COMPLETED', 5303.14, 0.00, 265.16, 5568.30, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (66, 9, 4, 652.92), (66, 22, 8, 147.26), (66, 53, 4, 199.29), (66, 61, 2, 358.11);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (67, 'INV-2026-0067', 36, 5, '2026-05-11 18:59:00', 'CARD', 'COMPLETED', 928.80, 27.86, 45.05, 945.99, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (67, 27, 8, 109.69), (67, 98, 8, 6.41);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (68, 'INV-2026-0068', 25, 1, '2026-05-11 19:17:00', 'CASH', 'COMPLETED', 1914.46, 0.00, 95.72, 2010.18, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (68, 30, 9, 42.74), (68, 35, 4, 88.21), (68, 43, 4, 294.24);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (69, 'INV-2026-0069', 43, 5, '2026-05-12 13:10:00', 'CASH', 'COMPLETED', 3911.38, 117.34, 189.70, 3983.74, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (69, 7, 4, 728.69), (69, 14, 4, 72.98), (69, 23, 10, 70.47);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (70, 'INV-2026-0070', 21, 2, '2026-05-15 16:20:00', 'CASH', 'COMPLETED', 333.85, 0.00, 16.69, 350.54, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (70, 42, 1, 333.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (71, 'INV-2026-0071', 23, 1, '2026-05-15 18:26:00', 'CARD', 'COMPLETED', 3101.08, 155.05, 0.00, 2946.03, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (71, 49, 6, 136.92), (71, 63, 6, 91.25), (71, 70, 2, 24.69), (71, 82, 4, 420.67);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (47, 'PO-2026-0047', 13, 2, '2026-05-16 12:00:00', 'COMPLETED', 10195.01, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (47, 3, 12, 775.82), (47, 92, 10, 53.69), (47, 93, 19, 18.33);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (72, 'INV-2026-0072', 42, 1, '2026-05-17 09:17:00', 'MOBILE_BANKING', 'COMPLETED', 4286.03, 0.00, 214.30, 4500.33, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (72, 3, 3, 886.11), (72, 42, 5, 319.41), (72, 96, 5, 6.13);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (73, 'INV-2026-0073', 18, 3, '2026-05-17 15:36:00', 'CASH', 'COMPLETED', 6402.06, 512.16, 0.00, 5889.90, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (73, 2, 2, 844.18), (73, 42, 2, 322.71), (73, 46, 9, 180.22), (73, 85, 5, 489.26);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (74, 'INV-2026-0074', NULL, 4, '2026-05-18 12:02:00', 'CARD', 'COMPLETED', 1003.81, 80.30, 46.18, 969.69, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (74, 18, 5, 28.25), (74, 68, 8, 36.71), (74, 92, 8, 71.11);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (75, 'INV-2026-0075', 39, 3, '2026-05-19 10:59:00', 'CASH', 'COMPLETED', 340.48, 0.00, 17.02, 357.50, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (75, 60, 7, 48.64);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (40, 'PO-2026-0040', 15, 3, '2026-05-20 16:58:00', 'COMPLETED', 8500.83, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (40, 1, 6, 773.13), (40, 21, 9, 73.06), (40, 35, 16, 65.61), (40, 53, 13, 165.75);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (76, 'INV-2026-0076', 26, 1, '2026-05-22 09:19:00', 'CASH', 'COMPLETED', 2065.56, 103.28, 98.11, 2060.39, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (76, 31, 3, 103.10), (76, 44, 9, 144.36), (76, 81, 1, 457.02);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (82, 'PO-2026-0082', 17, 2, '2026-05-22 17:39:00', 'COMPLETED', 2063.62, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (82, 34, 13, 46.91), (82, 73, 13, 74.31), (82, 87, 8, 60.97);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (77, 'INV-2026-0077', 20, 3, '2026-05-25 14:56:00', 'CARD', 'COMPLETED', 1865.27, 0.00, 93.26, 1958.53, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (77, 1, 1, 943.80), (77, 14, 4, 73.45), (77, 24, 1, 82.39), (77, 63, 6, 90.88);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (98, 'PO-2026-0098', 5, 3, '2026-05-26 17:39:00', 'COMPLETED', 1511.22, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (98, 56, 17, 48.68), (98, 59, 10, 54.07), (98, 93, 8, 17.87);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (78, 'INV-2026-0078', 35, 4, '2026-05-27 09:15:00', 'CARD', 'COMPLETED', 50.00, 0.00, 2.50, 52.50, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (78, 96, 8, 6.25);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (79, 'INV-2026-0079', 7, 5, '2026-05-27 19:43:00', 'CARD', 'COMPLETED', 4437.37, 0.00, 221.87, 4659.24, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (79, 2, 4, 869.80), (79, 42, 3, 319.39);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (80, 'INV-2026-0080', 9, 4, '2026-05-28 16:07:00', 'BANK_TRANSFER', 'COMPLETED', 1849.32, 0.00, 92.47, 1941.79, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (80, 47, 4, 281.77), (80, 79, 10, 26.84), (80, 89, 2, 201.68), (80, 98, 8, 6.31);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (81, 'INV-2026-0081', NULL, 3, '2026-05-29 14:58:00', 'CARD', 'COMPLETED', 296.16, 0.00, 0.00, 296.16, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (81, 21, 3, 98.72);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (82, 'INV-2026-0082', 8, 4, '2026-05-30 13:27:00', 'CARD', 'COMPLETED', 1887.83, 0.00, 0.00, 1887.83, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (82, 15, 1, 37.39), (82, 53, 5, 201.57), (82, 61, 2, 352.12), (82, 79, 5, 27.67);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (83, 'INV-2026-0083', 13, 3, '2026-05-31 12:36:00', 'MOBILE_BANKING', 'COMPLETED', 3711.68, 296.93, 170.74, 3585.49, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (83, 1, 2, 903.05), (83, 19, 4, 12.73), (83, 37, 3, 64.72), (83, 52, 10, 166.05);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (52, 'PO-2026-0052', 12, 4, '2026-06-01 09:28:00', 'COMPLETED', 10276.01, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (52, 47, 18, 224.62), (52, 51, 15, 224.66), (52, 81, 7, 358.33), (52, 88, 8, 44.33);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (84, 'INV-2026-0084', 14, 3, '2026-06-01 14:08:00', 'BANK_TRANSFER', 'COMPLETED', 1474.98, 0.00, 73.75, 1548.73, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (84, 37, 10, 64.09), (84, 72, 2, 251.28), (84, 77, 7, 47.36);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (85, 'INV-2026-0085', 48, 2, '2026-06-01 14:28:00', 'BANK_TRANSFER', 'COMPLETED', 3395.22, 169.76, 161.27, 3386.73, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (85, 42, 5, 331.06), (85, 62, 8, 126.53), (85, 64, 6, 121.28);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (86, 'INV-2026-0086', 26, 5, '2026-06-01 18:52:00', 'CASH', 'COMPLETED', 3360.48, 168.02, 0.00, 3192.46, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (86, 15, 6, 37.09), (86, 42, 5, 326.01), (86, 85, 3, 502.63);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (87, 'INV-2026-0087', 46, 3, '2026-06-02 19:11:00', 'CARD', 'COMPLETED', 2735.50, 82.07, 132.67, 2786.10, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (87, 36, 6, 45.86), (87, 40, 4, 357.44), (87, 61, 3, 341.51), (87, 96, 1, 6.05);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (94, 'PO-2026-0094', 2, 4, '2026-06-04 16:50:00', 'COMPLETED', 531.29, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (94, 20, 10, 11.18), (94, 56, 9, 46.61);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (88, 'INV-2026-0088', 43, 1, '2026-06-08 11:18:00', 'CASH', 'COMPLETED', 1170.65, 0.00, 58.53, 1229.18, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (88, 46, 6, 183.14), (88, 69, 1, 71.81);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (71, 'PO-2026-0071', 12, 3, '2026-06-08 12:13:00', 'COMPLETED', 1828.16, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (71, 38, 13, 9.44), (71, 91, 22, 77.52);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (81, 'PO-2026-0081', 6, 5, '2026-06-11 13:49:00', 'COMPLETED', 25001.39, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (81, 5, 18, 819.54), (81, 10, 8, 542.74), (81, 30, 6, 29.10), (81, 42, 20, 255.21), (81, 80, 21, 29.95);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (89, 'INV-2026-0089', NULL, 2, '2026-06-12 13:16:00', 'CARD', 'COMPLETED', 680.61, 34.03, 32.33, 678.91, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (89, 21, 7, 97.23);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (90, 'INV-2026-0090', 38, 5, '2026-06-13 11:33:00', 'CASH', 'COMPLETED', 1441.20, 115.30, 66.30, 1392.20, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (90, 85, 3, 480.40);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (91, 'INV-2026-0091', 27, 1, '2026-06-13 19:36:00', 'MOBILE_BANKING', 'COMPLETED', 1987.94, 159.04, 0.00, 1828.90, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (91, 15, 1, 37.67), (91, 58, 3, 390.63), (91, 84, 2, 389.19);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (28, 'PO-2026-0028', 4, 2, '2026-06-15 10:57:00', 'COMPLETED', 1945.11, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (28, 49, 16, 106.62), (28, 74, 17, 14.07);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (92, 'INV-2026-0092', 35, 5, '2026-06-17 11:59:00', 'CARD', 'COMPLETED', 48.21, 0.00, 0.00, 48.21, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (92, 33, 1, 48.21);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (44, 'PO-2026-0044', 7, 5, '2026-06-17 15:51:00', 'COMPLETED', 6574.01, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (44, 12, 21, 27.73), (44, 43, 16, 249.83), (44, 89, 12, 166.20);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (93, 'INV-2026-0093', 11, 1, '2026-06-19 18:05:00', 'CASH', 'COMPLETED', 1734.18, 138.73, 79.77, 1675.22, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (93, 82, 4, 430.78), (93, 95, 1, 11.06);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (94, 'INV-2026-0094', 8, 5, '2026-06-20 17:08:00', 'MOBILE_BANKING', 'COMPLETED', 6178.40, 0.00, 308.92, 6487.32, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (94, 5, 5, 934.33), (94, 21, 10, 98.34), (94, 31, 5, 104.67);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (36, 'PO-2026-0036', 17, 4, '2026-06-22 11:31:00', 'COMPLETED', 1621.30, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (36, 66, 7, 59.47), (36, 67, 9, 85.36), (36, 78, 15, 21.00), (36, 99, 9, 13.53);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (73, 'PO-2026-0073', 17, 1, '2026-06-23 10:43:00', 'COMPLETED', 5173.92, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (73, 28, 10, 120.46), (73, 41, 22, 155.42), (73, 60, 11, 32.24), (73, 99, 14, 13.96);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (95, 'INV-2026-0095', 22, 2, '2026-06-23 14:08:00', 'MOBILE_BANKING', 'COMPLETED', 8407.17, 420.36, 399.34, 8386.15, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (95, 2, 3, 856.69), (95, 4, 5, 1167.42);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (58, 'PO-2026-0058', 2, 2, '2026-06-24 11:05:00', 'COMPLETED', 2656.76, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (58, 11, 10, 74.99), (58, 37, 6, 47.63), (58, 64, 18, 90.06);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (46, 'PO-2026-0046', 2, 5, '2026-06-24 13:45:00', 'COMPLETED', 20131.39, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (46, 2, 17, 727.89), (46, 46, 8, 146.59), (46, 85, 15, 433.86), (46, 97, 16, 4.79);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (96, 'INV-2026-0096', 10, 1, '2026-06-27 16:51:00', 'MOBILE_BANKING', 'COMPLETED', 1742.05, 0.00, 0.00, 1742.05, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (96, 15, 9, 39.09), (96, 61, 4, 347.56);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (97, 'INV-2026-0097', 25, 3, '2026-06-28 13:14:00', 'CARD', 'COMPLETED', 726.52, 0.00, 36.33, 762.85, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (97, 61, 1, 349.76), (97, 63, 4, 94.19);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (98, 'INV-2026-0098', NULL, 1, '2026-06-29 12:38:00', 'CASH', 'COMPLETED', 309.48, 0.00, 15.47, 324.95, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (98, 91, 3, 103.16);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (99, 'INV-2026-0099', 22, 5, '2026-06-29 17:33:00', 'CARD', 'COMPLETED', 77.16, 6.17, 3.55, 74.54, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (99, 70, 3, 25.72);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (100, 'INV-2026-0100', 37, 5, '2026-06-30 12:49:00', 'CARD', 'COMPLETED', 1613.61, 129.09, 74.23, 1558.75, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (100, 36, 7, 47.15), (100, 42, 4, 320.89);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (101, 'INV-2026-0101', 34, 1, '2026-07-01 13:00:00', 'MOBILE_BANKING', 'COMPLETED', 3476.37, 104.29, 168.60, 3540.68, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (101, 4, 3, 1158.79);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (102, 'INV-2026-0102', 24, 4, '2026-07-01 17:50:00', 'BANK_TRANSFER', 'COMPLETED', 111.50, 0.00, 0.00, 111.50, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (102, 74, 5, 22.30);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (103, 'INV-2026-0103', 29, 3, '2026-07-03 18:22:00', 'CARD', 'COMPLETED', 3539.67, 106.19, 171.67, 3605.15, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (103, 4, 1, 1137.26), (103, 47, 5, 281.25), (103, 64, 8, 116.86), (103, 100, 8, 7.66);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (104, 'INV-2026-0104', 6, 4, '2026-07-06 10:46:00', 'CARD', 'COMPLETED', 971.01, 77.68, 44.67, 938.00, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (104, 17, 9, 72.12), (104, 31, 3, 107.31);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (105, 'INV-2026-0105', 44, 2, '2026-07-09 13:35:00', 'BANK_TRANSFER', 'COMPLETED', 5903.03, 0.00, 295.15, 6198.18, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (105, 4, 3, 1181.88), (105, 43, 2, 291.64), (105, 78, 3, 33.82), (105, 83, 5, 334.53);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (106, 'INV-2026-0106', 45, 2, '2026-07-09 19:49:00', 'MOBILE_BANKING', 'COMPLETED', 9846.88, 0.00, 492.34, 10339.22, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (106, 1, 5, 898.96), (106, 4, 4, 1145.11), (106, 71, 6, 79.70), (106, 86, 1, 293.44);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (107, 'INV-2026-0107', 9, 4, '2026-07-11 11:52:00', 'MOBILE_BANKING', 'COMPLETED', 1631.78, 0.00, 0.00, 1631.78, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (107, 31, 9, 106.08), (107, 60, 7, 47.90), (107, 80, 8, 42.72);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (108, 'INV-2026-0108', 37, 1, '2026-07-13 16:19:00', 'MOBILE_BANKING', 'COMPLETED', 7579.79, 227.39, 367.62, 7720.02, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (108, 4, 3, 1164.99), (108, 81, 5, 445.50), (108, 86, 5, 304.24), (108, 87, 4, 84.03);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (109, 'INV-2026-0109', 16, 3, '2026-07-14 19:10:00', 'CASH', 'COMPLETED', 3038.66, 0.00, 151.93, 3190.59, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (109, 6, 2, 614.98), (109, 24, 1, 85.71), (109, 51, 5, 276.87), (109, 61, 1, 338.64);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (110, 'INV-2026-0110', 12, 4, '2026-07-15 10:33:00', 'CASH', 'COMPLETED', 2087.19, 104.36, 99.14, 2081.97, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (110, 55, 7, 184.73), (110, 91, 8, 99.26);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (34, 'PO-2026-0034', 9, 5, '2026-07-15 13:16:00', 'COMPLETED', 5645.81, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (34, 25, 7, 88.03), (34, 26, 14, 2.72), (34, 38, 16, 9.77), (34, 47, 20, 241.76);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (111, 'INV-2026-0111', 37, 4, '2026-07-18 18:26:00', 'CASH', 'COMPLETED', 278.16, 13.91, 13.21, 277.46, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (111, 77, 6, 46.36);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (112, 'INV-2026-0112', 12, 1, '2026-07-19 13:29:00', 'CASH', 'COMPLETED', 1870.71, 149.66, 0.00, 1721.05, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (112, 6, 3, 623.57);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (113, 'INV-2026-0113', 34, 1, '2026-07-20 13:07:00', 'BANK_TRANSFER', 'COMPLETED', 313.68, 0.00, 15.68, 329.36, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (113, 31, 3, 104.56);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (43, 'PO-2026-0043', 6, 1, '2026-07-20 13:14:00', 'COMPLETED', 10668.92, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (43, 46, 19, 146.86), (43, 61, 21, 271.53), (43, 72, 7, 195.72), (43, 74, 21, 14.05), (43, 87, 8, 63.92);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (114, 'INV-2026-0114', 29, 3, '2026-07-21 11:57:00', 'CARD', 'COMPLETED', 2570.95, 0.00, 128.55, 2699.50, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (114, 40, 4, 349.73), (114, 44, 8, 140.34), (114, 68, 1, 36.01), (114, 98, 2, 6.65);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (115, 'INV-2026-0115', 38, 3, '2026-07-22 09:02:00', 'MOBILE_BANKING', 'COMPLETED', 2067.61, 165.41, 95.11, 1997.31, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (115, 21, 4, 98.71), (115, 77, 9, 46.88), (115, 84, 3, 390.51), (115, 93, 3, 26.44);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (67, 'PO-2026-0067', 11, 1, '2026-07-24 10:22:00', 'COMPLETED', 3280.04, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (67, 16, 19, 168.72), (67, 98, 22, 3.38);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (116, 'INV-2026-0116', 16, 1, '2026-07-25 10:17:00', 'CARD', 'COMPLETED', 649.67, 32.48, 30.86, 648.05, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (116, 14, 1, 70.78), (116, 21, 3, 98.31), (116, 78, 2, 34.78), (116, 99, 10, 21.44);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (39, 'PO-2026-0039', 14, 2, '2026-07-25 17:30:00', 'COMPLETED', 2306.91, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (39, 22, 9, 107.75), (39, 28, 11, 121.56);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (117, 'INV-2026-0117', NULL, 4, '2026-07-27 13:46:00', 'CASH', 'COMPLETED', 724.49, 0.00, 36.22, 760.71, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (117, 50, 3, 52.79), (117, 51, 2, 283.06);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (118, 'INV-2026-0118', 20, 1, '2026-07-31 11:28:00', 'CARD', 'COMPLETED', 12.50, 0.00, 0.63, 13.13, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (118, 96, 2, 6.25);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (37, 'PO-2026-0037', 17, 2, '2026-08-01 14:43:00', 'COMPLETED', 3968.86, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (37, 26, 19, 2.85), (37, 55, 17, 147.69), (37, 65, 7, 103.78), (37, 76, 18, 37.64);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (119, 'INV-2026-0119', 2, 1, '2026-08-03 16:22:00', 'CASH', 'COMPLETED', 2453.85, 122.69, 0.00, 2331.16, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (119, 85, 5, 490.77);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (120, 'INV-2026-0120', 33, 3, '2026-08-04 15:47:00', 'MOBILE_BANKING', 'COMPLETED', 2475.96, 123.80, 0.00, 2352.16, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (120, 1, 2, 942.51), (120, 88, 9, 65.66);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (121, 'INV-2026-0121', 45, 3, '2026-08-07 18:33:00', 'CASH', 'COMPLETED', 982.14, 0.00, 0.00, 982.14, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (121, 21, 5, 95.18), (121, 42, 1, 335.69), (121, 76, 3, 56.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (122, 'INV-2026-0122', 14, 4, '2026-08-08 13:33:00', 'MOBILE_BANKING', 'COMPLETED', 2463.45, 123.17, 117.01, 2457.29, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (122, 2, 2, 835.25), (122, 72, 3, 250.40), (122, 97, 5, 8.35);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (123, 'INV-2026-0123', 37, 1, '2026-08-10 13:43:00', 'MOBILE_BANKING', 'COMPLETED', 120.56, 3.62, 5.85, 122.79, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (123, 18, 4, 28.57), (123, 96, 1, 6.28);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (84, 'PO-2026-0084', 15, 5, '2026-08-11 09:34:00', 'COMPLETED', 14500.50, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (84, 4, 12, 987.33), (84, 17, 8, 54.50), (84, 69, 19, 53.66), (84, 87, 19, 63.00);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (89, 'PO-2026-0089', 12, 1, '2026-08-11 16:29:00', 'COMPLETED', 3693.94, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (89, 37, 22, 46.94), (89, 52, 14, 132.68), (89, 71, 14, 57.41);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (124, 'INV-2026-0124', 42, 3, '2026-08-14 15:14:00', 'MOBILE_BANKING', 'COMPLETED', 4385.21, 350.82, 201.72, 4236.11, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (124, 28, 9, 157.54), (124, 45, 5, 439.75), (124, 71, 10, 76.86);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (125, 'INV-2026-0125', 26, 1, '2026-08-16 16:23:00', 'CARD', 'COMPLETED', 1344.51, 107.56, 0.00, 1236.95, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (125, 13, 2, 88.25), (125, 24, 9, 84.19), (125, 31, 3, 103.28), (125, 48, 1, 100.46);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (126, 'INV-2026-0126', 10, 3, '2026-08-17 13:14:00', 'MOBILE_BANKING', 'COMPLETED', 3665.49, 0.00, 183.27, 3848.76, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (126, 51, 4, 276.42), (126, 67, 8, 110.07), (126, 83, 5, 335.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (127, 'INV-2026-0127', NULL, 4, '2026-08-20 15:22:00', 'CASH', 'COMPLETED', 9324.80, 0.00, 466.24, 9791.04, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (127, 1, 2, 925.05), (127, 4, 5, 1143.86), (127, 81, 4, 438.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (128, 'INV-2026-0128', 23, 3, '2026-08-25 13:40:00', 'MOBILE_BANKING', 'COMPLETED', 1268.85, 101.51, 0.00, 1167.34, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (128, 24, 6, 86.27), (128, 44, 5, 145.93), (128, 95, 2, 10.79);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (129, 'INV-2026-0129', 33, 1, '2026-08-26 12:11:00', 'CASH', 'COMPLETED', 1715.88, 137.27, 0.00, 1578.61, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (129, 8, 1, 809.77), (129, 24, 3, 84.57), (129, 42, 2, 326.20);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (130, 'INV-2026-0130', 40, 3, '2026-08-27 10:45:00', 'CARD', 'COMPLETED', 2698.27, 0.00, 134.91, 2833.18, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (130, 62, 7, 129.61), (130, 81, 4, 447.75);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (131, 'INV-2026-0131', 30, 5, '2026-08-27 11:33:00', 'MOBILE_BANKING', 'COMPLETED', 2313.69, 69.41, 112.21, 2356.49, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (131, 2, 2, 844.50), (131, 25, 5, 123.72), (131, 96, 1, 6.09);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (62, 'PO-2026-0062', 10, 2, '2026-08-27 11:36:00', 'COMPLETED', 9479.30, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (62, 2, 9, 725.08), (62, 63, 10, 68.97), (62, 65, 12, 107.04), (62, 89, 6, 155.24), (62, 96, 11, 4.36);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (132, 'INV-2026-0132', 17, 1, '2026-08-29 17:03:00', 'CARD', 'COMPLETED', 766.97, 0.00, 38.35, 805.32, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (132, 31, 7, 102.83), (132, 60, 1, 47.16);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (29, 'PO-2026-0029', 1, 3, '2026-08-30 12:45:00', 'COMPLETED', 10854.76, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (29, 5, 9, 780.00), (29, 9, 7, 540.39), (29, 97, 11, 4.73);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (133, 'INV-2026-0133', 34, 4, '2026-08-31 16:49:00', 'MOBILE_BANKING', 'COMPLETED', 5654.34, 169.63, 274.24, 5758.95, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (133, 4, 2, 1175.30), (133, 54, 4, 225.51), (133, 85, 5, 480.34);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (134, 'INV-2026-0134', 26, 2, '2026-09-01 11:46:00', 'CASH', 'COMPLETED', 1733.65, 0.00, 0.00, 1733.65, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (134, 37, 10, 66.82), (134, 42, 3, 333.77), (134, 95, 6, 10.69);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (135, 'INV-2026-0135', 12, 5, '2026-09-03 16:10:00', 'CARD', 'COMPLETED', 2700.94, 0.00, 0.00, 2700.94, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (135, 17, 7, 73.97), (135, 25, 6, 126.85), (135, 33, 10, 47.66), (135, 91, 9, 105.05);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (136, 'INV-2026-0136', 33, 5, '2026-09-04 17:49:00', 'MOBILE_BANKING', 'COMPLETED', 2925.05, 0.00, 146.25, 3071.30, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (136, 23, 5, 73.01), (136, 49, 4, 133.40), (136, 61, 1, 339.00), (136, 82, 4, 421.85);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (30, 'PO-2026-0030', 19, 3, '2026-09-06 16:35:00', 'COMPLETED', 10826.81, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (30, 45, 20, 353.79), (30, 80, 12, 30.01), (30, 81, 9, 365.63), (30, 97, 16, 4.58), (30, 100, 6, 4.49);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (95, 'PO-2026-0095', 11, 3, '2026-09-06 17:25:00', 'COMPLETED', 6316.54, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (95, 11, 21, 77.63), (95, 16, 19, 171.88), (95, 21, 15, 68.67), (95, 35, 6, 65.09);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (137, 'INV-2026-0137', 42, 2, '2026-09-06 19:34:00', 'CARD', 'COMPLETED', 3783.25, 189.16, 179.70, 3773.79, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (137, 6, 5, 617.78), (137, 60, 6, 48.61), (137, 65, 3, 134.23);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (91, 'PO-2026-0091', 14, 3, '2026-09-07 13:42:00', 'COMPLETED', 15681.04, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (91, 7, 21, 636.10), (91, 11, 13, 74.86), (91, 67, 9, 81.84), (91, 88, 14, 43.80);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (138, 'INV-2026-0138', 16, 5, '2026-09-08 12:32:00', 'CASH', 'COMPLETED', 73.20, 3.66, 0.00, 69.54, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (138, 100, 10, 7.32);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (50, 'PO-2026-0050', 16, 5, '2026-09-08 14:35:00', 'COMPLETED', 983.86, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (50, 36, 20, 33.10), (50, 68, 14, 22.99);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (139, 'INV-2026-0139', 15, 2, '2026-09-09 11:09:00', 'CARD', 'COMPLETED', 818.88, 0.00, 0.00, 818.88, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (139, 51, 3, 272.96);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (59, 'PO-2026-0059', 6, 1, '2026-09-10 11:45:00', 'COMPLETED', 4271.55, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (59, 25, 6, 96.55), (59, 86, 15, 246.15);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (76, 'PO-2026-0076', 8, 1, '2026-09-14 12:21:00', 'COMPLETED', 7375.96, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (76, 9, 8, 535.42), (76, 44, 14, 111.25), (76, 49, 15, 102.34);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (140, 'INV-2026-0140', 49, 3, '2026-09-14 17:57:00', 'CARD', 'COMPLETED', 2692.16, 0.00, 134.61, 2826.77, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (140, 9, 4, 645.74), (140, 68, 3, 36.40);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (141, 'INV-2026-0141', 46, 1, '2026-09-15 10:14:00', 'CASH', 'COMPLETED', 1748.80, 0.00, 0.00, 1748.80, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (141, 27, 10, 105.79), (141, 62, 5, 127.23), (141, 76, 1, 54.75);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (142, 'INV-2026-0142', 49, 3, '2026-09-16 15:08:00', 'CASH', 'COMPLETED', 631.67, 50.53, 0.00, 581.14, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (142, 45, 1, 430.83), (142, 91, 2, 100.42);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (143, 'INV-2026-0143', 39, 1, '2026-09-16 18:11:00', 'CASH', 'COMPLETED', 2125.57, 106.28, 100.96, 2120.25, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (143, 33, 8, 47.69), (143, 78, 9, 33.39), (143, 85, 3, 481.18);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (144, 'INV-2026-0144', 19, 5, '2026-09-17 10:46:00', 'CASH', 'COMPLETED', 7412.73, 593.02, 0.00, 6819.71, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (144, 1, 3, 917.61), (144, 7, 5, 706.14), (144, 24, 10, 81.50), (144, 66, 4, 78.55);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (87, 'PO-2026-0087', 15, 5, '2026-09-17 16:14:00', 'COMPLETED', 1247.68, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (87, 29, 11, 5.39), (87, 71, 21, 56.59);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (66, 'PO-2026-0066', 5, 2, '2026-09-20 09:34:00', 'COMPLETED', 5614.87, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (66, 26, 20, 2.71), (66, 46, 13, 149.71), (66, 62, 22, 94.20), (66, 88, 15, 47.40), (66, 92, 16, 51.94);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (145, 'INV-2026-0145', 16, 4, '2026-09-20 11:05:00', 'CASH', 'COMPLETED', 832.38, 41.62, 39.54, 830.30, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (145, 29, 2, 9.73), (145, 61, 1, 354.76), (145, 67, 4, 114.54);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (146, 'INV-2026-0146', NULL, 4, '2026-09-21 11:51:00', 'MOBILE_BANKING', 'COMPLETED', 1673.46, 0.00, 83.67, 1757.13, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (146, 5, 1, 949.96), (146, 13, 6, 87.52), (146, 53, 1, 192.33), (146, 96, 1, 6.05);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (147, 'INV-2026-0147', 32, 2, '2026-09-21 15:49:00', 'CASH', 'COMPLETED', 279.24, 0.00, 13.96, 293.20, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (147, 51, 1, 268.46), (147, 95, 1, 10.78);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (148, 'INV-2026-0148', 4, 1, '2026-09-21 17:46:00', 'CASH', 'COMPLETED', 936.63, 0.00, 0.00, 936.63, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (148, 1, 1, 936.63);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (149, 'INV-2026-0149', 15, 4, '2026-09-24 16:04:00', 'MOBILE_BANKING', 'COMPLETED', 888.12, 44.41, 42.19, 885.90, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (149, 45, 2, 444.06);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (72, 'PO-2026-0072', 17, 2, '2026-09-26 13:51:00', 'COMPLETED', 3561.18, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (72, 19, 16, 7.38), (72, 44, 20, 107.58), (72, 73, 18, 71.75);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (150, 'INV-2026-0150', NULL, 4, '2026-09-28 09:35:00', 'CASH', 'COMPLETED', 2331.66, 186.53, 107.26, 2252.39, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (150, 4, 2, 1165.83);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (96, 'PO-2026-0096', 7, 2, '2026-09-29 16:18:00', 'COMPLETED', 30845.36, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (96, 2, 18, 684.57), (96, 4, 19, 974.90);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (151, 'INV-2026-0151', 2, 4, '2026-09-29 18:02:00', 'CASH', 'COMPLETED', 3124.30, 156.22, 0.00, 2968.08, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (151, 1, 3, 942.55), (151, 86, 1, 296.65);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (152, 'INV-2026-0152', 31, 5, '2026-09-30 18:16:00', 'CARD', 'COMPLETED', 3376.60, 270.13, 155.32, 3261.79, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (152, 42, 5, 324.76), (152, 53, 8, 203.80), (152, 94, 8, 15.30);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (153, 'INV-2026-0153', 45, 5, '2026-10-01 15:02:00', 'MOBILE_BANKING', 'COMPLETED', 5378.31, 0.00, 0.00, 5378.31, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (153, 4, 3, 1155.41), (153, 13, 2, 90.84), (153, 52, 10, 173.04);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (78, 'PO-2026-0078', 19, 3, '2026-10-01 15:56:00', 'COMPLETED', 4879.98, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (78, 43, 8, 244.63), (78, 47, 10, 240.98), (78, 70, 19, 15.74), (78, 74, 16, 13.38);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (154, 'INV-2026-0154', 9, 4, '2026-10-01 16:03:00', 'CASH', 'COMPLETED', 4843.40, 0.00, 0.00, 4843.40, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (154, 3, 3, 896.57), (154, 21, 9, 96.10), (154, 51, 3, 277.23), (154, 54, 2, 228.55);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (61, 'PO-2026-0061', 11, 3, '2026-10-02 09:10:00', 'COMPLETED', 4771.83, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (61, 58, 15, 303.41), (61, 93, 12, 18.39);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (155, 'INV-2026-0155', 44, 3, '2026-10-03 15:16:00', 'CASH', 'COMPLETED', 1615.14, 129.21, 74.30, 1560.23, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (155, 19, 5, 13.07), (155, 49, 3, 137.42), (155, 64, 9, 120.81), (155, 96, 8, 6.28);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (86, 'PO-2026-0086', 13, 1, '2026-10-04 11:48:00', 'COMPLETED', 7930.97, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (86, 43, 13, 242.26), (86, 85, 11, 434.69);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (156, 'INV-2026-0156', 44, 4, '2026-10-04 17:45:00', 'CARD', 'COMPLETED', 487.60, 0.00, 0.00, 487.60, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (156, 21, 5, 97.52);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (157, 'INV-2026-0157', NULL, 4, '2026-10-05 14:44:00', 'MOBILE_BANKING', 'COMPLETED', 1338.03, 0.00, 66.90, 1404.93, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (157, 16, 2, 212.02), (157, 62, 7, 130.57);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (158, 'INV-2026-0158', 6, 2, '2026-10-05 19:39:00', 'CARD', 'COMPLETED', 4246.71, 0.00, 212.34, 4459.05, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (158, 4, 3, 1167.48), (158, 20, 3, 18.89), (158, 39, 6, 114.60);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (159, 'INV-2026-0159', 42, 2, '2026-10-07 16:47:00', 'CASH', 'COMPLETED', 3842.66, 0.00, 192.13, 4034.79, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (159, 5, 1, 980.94), (159, 7, 2, 734.47), (159, 12, 9, 39.16), (159, 61, 3, 346.78);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (160, 'INV-2026-0160', 49, 3, '2026-10-08 10:19:00', 'BANK_TRANSFER', 'COMPLETED', 1420.03, 71.00, 67.45, 1416.48, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (160, 51, 2, 270.79), (160, 58, 1, 389.50), (160, 59, 7, 69.85);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (38, 'PO-2026-0038', 3, 2, '2026-10-08 13:04:00', 'COMPLETED', 3693.70, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (38, 26, 21, 2.69), (38, 48, 12, 78.38), (38, 59, 10, 55.15), (38, 71, 15, 58.45), (38, 87, 20, 63.42);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (64, 'PO-2026-0064', 4, 3, '2026-10-08 16:17:00', 'COMPLETED', 7796.95, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (64, 39, 11, 87.33), (64, 65, 8, 106.54), (64, 78, 15, 22.20), (64, 90, 20, 282.55);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (31, 'PO-2026-0031', 1, 2, '2026-10-09 10:19:00', 'COMPLETED', 2197.87, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (31, 55, 12, 148.82), (31, 60, 10, 31.69), (31, 74, 7, 13.59);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (161, 'INV-2026-0161', 40, 1, '2026-10-10 17:05:00', 'MOBILE_BANKING', 'COMPLETED', 704.76, 0.00, 35.24, 740.00, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (161, 21, 3, 98.42), (161, 56, 6, 68.25);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (49, 'PO-2026-0049', 19, 2, '2026-10-11 14:15:00', 'COMPLETED', 13268.94, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (49, 9, 21, 541.15), (49, 28, 13, 116.31), (49, 79, 6, 18.11), (49, 93, 14, 17.49), (49, 100, 9, 4.36);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (35, 'PO-2026-0035', 19, 1, '2026-10-12 12:52:00', 'COMPLETED', 4353.93, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (35, 25, 7, 95.50), (35, 51, 17, 216.79);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (162, 'INV-2026-0162', 42, 1, '2026-10-14 14:40:00', 'MOBILE_BANKING', 'COMPLETED', 1369.86, 0.00, 68.49, 1438.35, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (162, 32, 7, 181.50), (162, 35, 1, 86.62), (162, 96, 2, 6.37);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (163, 'INV-2026-0163', 31, 3, '2026-10-16 15:34:00', 'BANK_TRANSFER', 'COMPLETED', 2320.80, 185.66, 0.00, 2135.14, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (163, 9, 3, 637.23), (163, 16, 1, 209.43), (163, 73, 2, 99.84);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (164, 'INV-2026-0164', 21, 3, '2026-10-17 19:01:00', 'CASH', 'COMPLETED', 96.67, 0.00, 0.00, 96.67, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (164, 21, 1, 96.67);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (165, 'INV-2026-0165', 19, 2, '2026-10-20 13:17:00', 'CARD', 'COMPLETED', 668.26, 33.41, 31.74, 666.59, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (165, 42, 2, 334.13);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (166, 'INV-2026-0166', 6, 1, '2026-10-20 14:10:00', 'CASH', 'COMPLETED', 670.60, 53.65, 30.85, 647.80, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (166, 30, 10, 42.85), (166, 60, 5, 48.42);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (167, 'INV-2026-0167', 22, 4, '2026-10-25 18:57:00', 'CASH', 'COMPLETED', 2777.28, 0.00, 0.00, 2777.28, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (167, 45, 4, 432.54), (167, 83, 3, 349.04);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (74, 'PO-2026-0074', 16, 4, '2026-10-26 10:04:00', 'COMPLETED', 3549.65, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (74, 21, 11, 74.30), (74, 55, 9, 143.84), (74, 71, 19, 58.81), (74, 79, 18, 17.80);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (93, 'PO-2026-0093', 18, 2, '2026-10-26 12:49:00', 'COMPLETED', 7802.18, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (93, 38, 6, 9.45), (93, 39, 16, 86.68), (93, 58, 20, 317.93);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (168, 'INV-2026-0168', 35, 1, '2026-10-28 18:36:00', 'CASH', 'COMPLETED', 4720.55, 0.00, 236.03, 4956.58, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (168, 1, 4, 941.31), (168, 34, 2, 63.16), (168, 52, 3, 164.17), (168, 57, 4, 84.12);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (169, 'INV-2026-0169', NULL, 1, '2026-10-29 09:26:00', 'CASH', 'COMPLETED', 773.30, 0.00, 38.67, 811.97, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (169, 66, 10, 77.33);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (170, 'INV-2026-0170', 39, 2, '2026-10-29 13:32:00', 'BANK_TRANSFER', 'COMPLETED', 4275.58, 342.05, 196.68, 4130.21, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (170, 4, 3, 1121.61), (170, 27, 5, 106.99), (170, 69, 5, 75.16);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (79, 'PO-2026-0079', 16, 1, '2026-10-29 16:11:00', 'COMPLETED', 7956.88, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (79, 10, 10, 576.75), (79, 14, 7, 53.50), (79, 36, 18, 34.14), (79, 62, 10, 94.98), (79, 99, 18, 13.92);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (171, 'INV-2026-0171', 13, 5, '2026-10-30 14:57:00', 'MOBILE_BANKING', 'COMPLETED', 1974.63, 98.73, 93.80, 1969.70, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (171, 34, 4, 64.08), (171, 42, 4, 331.39), (171, 50, 3, 51.25), (171, 60, 5, 47.80);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (54, 'PO-2026-0054', 10, 2, '2026-11-03 12:39:00', 'COMPLETED', 4245.92, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (54, 9, 6, 517.32), (54, 12, 22, 28.76), (54, 74, 12, 13.92), (54, 75, 12, 28.52);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (172, 'INV-2026-0172', 35, 3, '2026-11-06 12:49:00', 'CASH', 'COMPLETED', 2300.14, 0.00, 115.01, 2415.15, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (172, 20, 8, 19.01), (172, 53, 5, 203.41), (172, 73, 10, 99.37), (172, 77, 3, 45.77);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (173, 'INV-2026-0173', 34, 5, '2026-11-07 19:15:00', 'CASH', 'COMPLETED', 1039.74, 51.99, 0.00, 987.75, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (173, 54, 2, 234.15), (173, 73, 6, 95.24);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (174, 'INV-2026-0174', 40, 5, '2026-11-08 09:11:00', 'BANK_TRANSFER', 'COMPLETED', 6520.94, 0.00, 326.05, 6846.99, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (174, 4, 5, 1125.33), (174, 34, 5, 64.97), (174, 52, 3, 173.64), (174, 60, 1, 48.52);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (97, 'PO-2026-0097', 7, 1, '2026-11-09 12:33:00', 'COMPLETED', 9098.84, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (97, 55, 21, 147.28), (97, 61, 16, 288.21), (97, 73, 19, 73.40);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (175, 'INV-2026-0175', NULL, 4, '2026-11-09 12:36:00', 'CARD', 'COMPLETED', 1025.87, 82.07, 47.19, 990.99, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (175, 1, 1, 940.44), (175, 24, 1, 85.43);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (176, 'INV-2026-0176', 32, 3, '2026-11-10 11:28:00', 'MOBILE_BANKING', 'COMPLETED', 6880.07, 0.00, 0.00, 6880.07, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (176, 4, 3, 1147.32), (176, 40, 5, 356.36), (176, 42, 1, 333.10), (176, 45, 3, 441.07);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (177, 'INV-2026-0177', NULL, 4, '2026-11-12 17:20:00', 'CASH', 'COMPLETED', 339.44, 0.00, 0.00, 339.44, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (177, 61, 1, 339.44);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (178, 'INV-2026-0178', 27, 1, '2026-11-17 19:43:00', 'CASH', 'COMPLETED', 2162.65, 0.00, 108.13, 2270.78, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (178, 14, 1, 71.61), (178, 29, 2, 9.72), (178, 82, 5, 414.32);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (179, 'INV-2026-0179', 49, 4, '2026-11-20 17:22:00', 'BANK_TRANSFER', 'COMPLETED', 3751.78, 112.55, 181.96, 3821.19, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (179, 51, 4, 278.26), (179, 64, 2, 118.87), (179, 67, 5, 111.52), (179, 90, 5, 368.68);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (180, 'INV-2026-0180', 12, 5, '2026-11-25 17:11:00', 'BANK_TRANSFER', 'COMPLETED', 2160.61, 64.82, 104.79, 2200.58, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (180, 34, 9, 63.52), (180, 71, 7, 76.57), (180, 72, 3, 248.88), (180, 86, 1, 306.30);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (181, 'INV-2026-0181', 12, 2, '2026-11-26 16:32:00', 'MOBILE_BANKING', 'COMPLETED', 2523.73, 75.71, 122.40, 2570.42, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (181, 9, 3, 630.23), (181, 78, 7, 33.67), (181, 80, 9, 44.15);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (182, 'INV-2026-0182', 34, 5, '2026-11-27 09:04:00', 'MOBILE_BANKING', 'COMPLETED', 1262.50, 101.00, 0.00, 1161.50, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (182, 55, 4, 188.98), (182, 85, 1, 506.58);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (183, 'INV-2026-0183', 37, 1, '2026-11-27 18:50:00', 'MOBILE_BANKING', 'COMPLETED', 747.21, 37.36, 35.49, 745.34, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (183, 72, 1, 250.12), (183, 85, 1, 497.09);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (184, 'INV-2026-0184', 3, 1, '2026-11-28 10:41:00', 'CASH', 'COMPLETED', 2900.41, 232.03, 133.42, 2801.80, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (184, 24, 9, 83.33), (184, 25, 3, 125.90), (184, 26, 4, 5.51), (184, 40, 5, 350.14);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (185, 'INV-2026-0185', NULL, 5, '2026-11-28 17:11:00', 'BANK_TRANSFER', 'COMPLETED', 2957.23, 0.00, 147.86, 3105.09, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (185, 14, 2, 71.91), (185, 30, 7, 41.91), (185, 44, 10, 143.98), (185, 49, 8, 135.03);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (186, 'INV-2026-0186', NULL, 1, '2026-11-29 11:14:00', 'MOBILE_BANKING', 'COMPLETED', 2627.96, 78.84, 0.00, 2549.12, 'Walk-in sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (186, 41, 5, 204.22), (186, 71, 9, 79.40), (186, 81, 2, 446.13);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (187, 'INV-2026-0187', 29, 2, '2026-11-30 14:47:00', 'CARD', 'COMPLETED', 288.52, 0.00, 0.00, 288.52, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (187, 14, 4, 72.13);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (100, 'PO-2026-0100', 17, 3, '2026-12-01 09:51:00', 'COMPLETED', 2328.51, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (100, 54, 12, 186.32), (100, 96, 8, 4.04), (100, 98, 17, 3.55);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (188, 'INV-2026-0188', 29, 2, '2026-12-02 10:45:00', 'MOBILE_BANKING', 'COMPLETED', 1281.66, 38.45, 62.16, 1305.37, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (188, 22, 4, 145.49), (188, 23, 5, 70.76), (188, 39, 3, 115.30);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (189, 'INV-2026-0189', 42, 4, '2026-12-04 14:25:00', 'CASH', 'COMPLETED', 1248.18, 0.00, 62.41, 1310.59, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (189, 18, 3, 27.64), (189, 20, 2, 18.05), (189, 21, 10, 97.88), (189, 99, 7, 21.48);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (190, 'INV-2026-0190', 24, 4, '2026-12-05 16:31:00', 'CASH', 'COMPLETED', 433.11, 0.00, 0.00, 433.11, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (190, 26, 6, 5.47), (190, 48, 3, 101.31), (190, 60, 2, 48.18);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (191, 'INV-2026-0191', 24, 1, '2026-12-06 18:27:00', 'BANK_TRANSFER', 'COMPLETED', 6112.67, 0.00, 305.63, 6418.30, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (191, 4, 5, 1161.75), (191, 43, 1, 303.92);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (63, 'PO-2026-0063', 12, 3, '2026-12-07 16:31:00', 'COMPLETED', 8651.50, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (63, 28, 20, 116.75), (63, 35, 6, 68.10), (63, 88, 8, 47.22), (63, 90, 18, 307.23);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (41, 'PO-2026-0041', 7, 2, '2026-12-09 15:22:00', 'COMPLETED', 3432.68, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (41, 17, 10, 53.48), (41, 43, 12, 235.69), (41, 97, 15, 4.64);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (192, 'INV-2026-0192', 43, 2, '2026-12-10 14:27:00', 'CASH', 'CANCELLED', 843.56, 67.48, 38.80, 814.88, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (192, 13, 3, 90.85), (192, 20, 4, 18.98), (192, 21, 1, 96.37), (192, 76, 7, 56.96);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (69, 'PO-2026-0069', 16, 1, '2026-12-10 14:42:00', 'COMPLETED', 2527.68, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (69, 20, 21, 11.20), (69, 26, 14, 2.67), (69, 81, 6, 375.85);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (193, 'INV-2026-0193', 28, 1, '2026-12-12 18:57:00', 'MOBILE_BANKING', 'COMPLETED', 3447.21, 103.42, 167.19, 3510.98, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (193, 3, 2, 890.75), (193, 21, 1, 98.72), (193, 28, 7, 155.01), (193, 71, 6, 80.32);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (194, 'INV-2026-0194', 15, 3, '2026-12-13 16:01:00', 'MOBILE_BANKING', 'COMPLETED', 1808.49, 0.00, 0.00, 1808.49, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (194, 34, 1, 62.94), (194, 52, 10, 170.28), (194, 97, 5, 8.55);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (195, 'INV-2026-0195', 1, 5, '2026-12-13 18:26:00', 'BANK_TRANSFER', 'COMPLETED', 254.32, 12.72, 12.08, 253.68, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (195, 93, 8, 27.20), (195, 96, 6, 6.12);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (196, 'INV-2026-0196', 3, 1, '2026-12-14 16:47:00', 'CARD', 'COMPLETED', 1791.56, 143.32, 82.41, 1730.65, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (196, 51, 5, 282.60), (196, 84, 1, 378.56);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (197, 'INV-2026-0197', 9, 5, '2026-12-17 15:19:00', 'MOBILE_BANKING', 'COMPLETED', 3041.24, 91.24, 0.00, 2950.00, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (197, 38, 8, 15.30), (197, 55, 6, 186.43), (197, 83, 5, 346.66), (197, 97, 8, 8.37);
INSERT INTO purchases (purchase_id, invoice_number, supplier_id, created_by, purchase_date, status, total_amount, notes) VALUES (57, 'PO-2026-0057', 12, 4, '2026-12-20 09:07:00', 'COMPLETED', 18186.12, 'Seeded stock replenishment');
INSERT INTO purchase_items (purchase_id, product_id, quantity, unit_cost) VALUES (57, 1, 16, 763.34), (57, 11, 10, 72.14), (57, 16, 20, 169.28), (57, 20, 20, 11.46), (57, 65, 16, 102.28);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (198, 'INV-2026-0198', 22, 2, '2026-12-20 19:03:00', 'BANK_TRANSFER', 'COMPLETED', 5069.66, 405.57, 233.20, 4897.29, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (198, 1, 4, 892.49), (198, 85, 3, 499.90);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (199, 'INV-2026-0199', 3, 1, '2026-12-26 12:24:00', 'CARD', 'COMPLETED', 5025.82, 251.29, 238.73, 5013.26, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (199, 2, 5, 863.92), (199, 33, 3, 50.12), (199, 47, 2, 277.93);
INSERT INTO sales (sale_id, invoice_number, customer_id, created_by, sale_date, payment_method, status, subtotal, discount_amount, tax_amount, total_amount, notes) VALUES (200, 'INV-2026-0200', 7, 1, '2026-12-26 13:37:00', 'CASH', 'COMPLETED', 1070.52, 85.64, 49.24, 1034.12, 'Seeded customer sale');
INSERT INTO sale_items (sale_id, product_id, quantity, unit_price) VALUES (200, 51, 4, 267.63);
COMMIT;

SET @app_user_id = NULL;
