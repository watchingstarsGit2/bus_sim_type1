-- BusBoss Seed Data
-- This migration populates the database with sample data for testing and demonstration

-- Insert sample users with 5000 BBucks each
INSERT INTO users (id, email, username, display_name, bbucks_balance, level, is_active, created_at, updated_at) VALUES
('00000000-0000-0000-0000-000000000001', 'demo1@busboss.com', 'player1', 'Alex Johnson', 5000, 3, true, NOW() - INTERVAL '30 days', NOW()),
('00000000-0000-0000-0000-000000002', 'demo2@busboss.com', 'player2', 'Sarah Williams', 5000, 2, true, NOW() - INTERVAL '15 days', NOW());

-- Insert companies for each user
INSERT INTO companies (id, owner_id, name, total_offices, total_buses, total_routes, level, created_at, updated_at) VALUES
('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'Alex Transit Co.', 3, 6, 8, 3, NOW() - INTERVAL '30 days', NOW()),
('20000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000002', 'Sarah Bus Lines', 2, 3, 4, 2, NOW() - INTERVAL '15 days', NOW());

-- Insert branches for Alex Transit Co.
INSERT INTO branches (id, company_id, name, city, address, latitude, longitude, capacity, level, upgrade_cost, daily_revenue, total_revenue, is_headquarters, created_at, updated_at) VALUES
('30000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'Main Headquarters', 'New York', '123 Broadway, New York, NY 10001', 40.7128, -74.0060, 100, 3, 2500, 1500, 45000, true, NOW() - INTERVAL '30 days', NOW()),
('30000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001', 'Brooklyn Branch', 'Brooklyn', '456 Atlantic Ave, Brooklyn, NY 11217', 40.6892, -73.9442, 75, 2, 1800, 800, 24000, false, NOW() - INTERVAL '25 days', NOW()),
('30000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000001', 'Queens Hub', 'Queens', '789 Queens Blvd, Queens, NY 11373', 40.7282, -73.7949, 60, 1, 1200, 500, 15000, false, NOW() - INTERVAL '20 days', NOW());

-- Insert branches for Sarah Bus Lines
INSERT INTO branches (id, company_id, name, city, address, latitude, longitude, capacity, level, upgrade_cost, daily_revenue, total_revenue, is_headquarters, created_at, updated_at) VALUES
('40000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000002', 'Downtown Station', 'Los Angeles', '123 Hollywood Blvd, Los Angeles, CA 90028', 34.0522, -118.2437, 80, 2, 2000, 1200, 36000, true, NOW() - INTERVAL '15 days', NOW()),
('40000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000002', 'Santa Monica Office', 'Santa Monica', '456 Ocean Ave, Santa Monica, CA 90401', 34.0195, -118.4912, 50, 1, 1500, 600, 18000, false, NOW() - INTERVAL '10 days', NOW());

-- Update companies to set headquarters
UPDATE companies SET headquarters_id = '30000000-0000-0000-0000-000000000001' WHERE id = '10000000-0000-0000-0000-000000000001';
UPDATE companies SET headquarters_id = '40000000-0000-0000-0000-000000000001' WHERE id = '20000000-0000-0000-0000-000000000002';

-- Insert buses for Alex Transit Co.
INSERT INTO buses (id, company_id, branch_id, model, license_plate, passenger_capacity, cargo_capacity_kg, purchase_cost, maintenance_cost, fuel_efficiency, status, image_url, video_url, maintenance_last_at, maintenance_next_at, created_at, updated_at) VALUES
('50000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', 'Mercedes-Benz Citaro', 'ABC-123', 50, 200, 85000, 250, 1.2, 'active', 'https://example.com/bus1.jpg', 'https://example.com/bus1-preview.mp4', NOW() - INTERVAL '7 days', NOW() + INTERVAL '23 days', NOW() - INTERVAL '30 days', NOW()),
('50000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', 'Volvo B8R', 'DEF-456', 40, 150, 72000, 200, 1.1, 'active', 'https://example.com/bus2.jpg', 'https://example.com/bus2-preview.mp4', NOW() - INTERVAL '14 days', NOW() + INTERVAL '16 days', NOW() - INTERVAL '25 days', NOW()),
('50000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000002', 'MAN Lion City', 'GHI-789', 35, 100, 65000, 180, 0.9, 'maintenance', 'https://example.com/bus3.jpg', 'https://example.com/bus3-preview.mp4', NOW() - INTERVAL '35 days', NOW() - INTERVAL '5 days', NOW() - INTERVAL '20 days', NOW()),
('50000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000002', 'Scania Touring', 'JKL-012', 45, 300, 95000, 300, 1.0, 'active', 'https://example.com/bus4.jpg', 'https://example.com/bus4-preview.mp4', NOW() - INTERVAL '20 days', NOW() + INTERVAL '10 days', NOW() - INTERVAL '15 days', NOW()),
('50000000-0000-0000-0000-000000000005', '10000000-0000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000002', 'Neoplan Centroliner', 'MNO-345', 60, 400, 120000, 350, 0.8, 'active', 'https://example.com/bus5.jpg', 'https://example.com/bus5-preview.mp4', NOW() - INTERVAL '12 days', NOW() + INTERVAL '18 days', NOW() - INTERVAL '10 days', NOW()),
('50000000-0000-0000-0000-000000000006', '10000000-0000-0000-0000-000000000003', '30000000-0000-0000-0000-000000000003', 'Iveco Crossway', 'PQR-678', 30, 50, 45000, 150, 1.3, 'active', 'https://example.com/bus6.jpg', 'https://example.com/bus6-preview.mp4', NOW() - INTERVAL '8 days', NOW() + INTERVAL '22 days', NOW() - INTERVAL '5 days', NOW());

-- Insert buses for Sarah Bus Lines
INSERT INTO buses (id, company_id, branch_id, model, license_plate, passenger_capacity, cargo_capacity_kg, purchase_cost, maintenance_cost, fuel_efficiency, status, image_url, video_url, maintenance_last_at, maintenance_next_at, created_at, updated_at) VALUES
('60000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-0000-000000000001', 'New Flyer LF', 'SAR-001', 25, 80, 55000, 180, 1.0, 'active', 'https://example.com/bus7.jpg', 'https://example.com/bus7-preview.mp4', NOW() - INTERVAL '5 days', NOW() + INTERVAL '25 days', NOW() - INTERVAL '12 days', NOW()),
('60000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-0000-000000000002', 'Gillig Phantom', 'SAR-002', 30, 120, 62000, 220, 0.95, 'active', 'https://example.com/bus8.jpg', 'https://example.com/bus8-preview.mp4', NOW() - INTERVAL '18 days', NOW() + INTERVAL '12 days', NOW() - INTERVAL '10 days', NOW()),
('60000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-000000000002', 'MCI J4500', 'SAR-003', 40, 200, 78000, 250, 0.85, 'maintenance', 'https://example.com/bus9.jpg', 'https://example.com/bus9-preview.mp4', NOW() - INTERVAL '40 days', NOW() - INTERVAL '10 days', NOW() - INTERVAL '8 days', NOW());

-- Insert routes for Alex Transit Co.
INSERT INTO routes (id, company_id, origin_branch_id, destination_branch_id, name, distance_km, estimated_time_minutes, difficulty_level, base_fare, cargo_fare_per_kg, is_active, popular_stops, map_image_url, video_preview_url, created_at, updated_at) VALUES
('70000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000002', 'NYC to Brooklyn Express', 15, 45, 2, 25, 2, true, '["Times Square", "Barclays Center"]', 'https://example.com/route1-map.jpg', 'https://example.com/route1-preview.mp4', NOW() - INTERVAL '25 days', NOW()),
('70000000-0000-0000-0000-000000000002', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-000000000001', '30000000-0000-0000-0000-000000000003', 'Brooklyn to Queens Route', 12, 35, 1, 20, 3, true, '["Downtown Brooklyn", "Jamaica Center"]', 'https://example.com/route2-map.jpg', 'https://example.com/route2-preview.mp4', NOW() - INTERVAL '20 days', NOW()),
('70000000-0000-0000-0000-000000000003', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-000000000002', '30000000-0000-0000-0000-000000000001', 'Queens Circular', 18, 50, 3, 30, 4, true, '["Flushing", "Astoria", "Long Island City"]', 'https://example.com/route3-map.jpg', 'https://example.com/route3-preview.mp4', NOW() - INTERVAL '18 days', NOW()),
('70000000-0000-0000-0000-000000000004', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-000000000003', '30000000-0000-0000-000000000002', 'Manhattan Express', 25, 75, 4, 45, 5, true, '["Central Park", "Wall Street", "Grand Central"]', 'https://example.com/route4-map.jpg', 'https://example.com/route4-preview.mp4', NOW() - INTERVAL '15 days', NOW()),
('70000000-0000-0000-0000-000000000005', '10000000-0000-0000-0000-000000000003', '30000000-0000-0000-000000000002', '30000000-0000-0000-000000000001', 'Airport Shuttle', 30, 90, 3, 50, 8, true, '["JFK Airport", "LGA Airport", "Newark Airport"]', 'https://example.com/route5-map.jpg', 'https://example.com/route5-preview.mp4', NOW() - INTERVAL '10 days', NOW()),
('70000000-0000-0000-0000-000000000006', '10000000-0000-0000-0000-000000000003', '30000000-0000-0000-000000000003', '30000000-0000-0000-000000000002', 'Long Island Commuter', 40, 120, 5, 60, 10, true, '["Hempstead", "Mineola", "Ronkonkoma"]', 'https://example.com/route6-map.jpg', 'https://example.com/route6-preview.mp4', NOW() - INTERVAL '8 days', NOW()),
('70000000-0000-0000-0000-000000000007', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-000000000003', '30000000-0000-0000-000000000003', 'Brooklyn Tech Route', 22, 65, 2, 35, 4, true, '["DUMBO", "Williamsburg", "Navy Yard"]', 'https://example.com/route7-map.jpg', 'https://example.com/route7-preview.mp4', NOW() - INTERVAL '5 days', NOW()),
('70000000-0000-0000-0000-000000000008', '10000000-0000-0000-0000-000000000001', '30000000-0000-0000-000000000003', '30000000-0000-0000-000000000003', 'Statue Island Express', 8, 25, 1, 15, 2, false, '["Statue of Liberty", "Ellis Island"]', 'https://example.com/route8-map.jpg', 'https://example.com/route8-preview.mp4', NOW() - INTERVAL '30 days', NOW());

-- Insert routes for Sarah Bus Lines
INSERT INTO routes (id, company_id, origin_branch_id, destination_branch_id, name, distance_km, estimated_time_minutes, difficulty_level, base_fare, cargo_fare_per_kg, is_active, popular_stops, map_image_url, video_preview_url, created_at, updated_at) VALUES
('80000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-0000-000000000001', '40000000-0000-0000-0000-000000000002', 'Hollywood to Santa Monica', 25, 60, 3, 40, 6, true, '["Beverly Hills", "West Hollywood"]', 'https://example.com/route9-map.jpg', 'https://example.com/route9-preview.mp4', NOW() - INTERVAL '12 days', NOW()),
('80000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-000000000001', '40000000-0000-0000-000000000001', 'LAX Downtown Loop', 35, 90, 4, 55, 8, true, '["LAX", "Marina Del Rey"]', 'https://example.com/route10-map.jpg', 'https://example.com/route10-preview.mp4', NOW() - INTERVAL '8 days', NOW()),
('80000000-0000-0000-0000-000000000003', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-000000000002', '40000000-0000-0000-000000000002', 'Pacific Coast Highway', 80, 150, 5, 80, 12, true, '["Malibu", "Santa Barbara", "Ventura"]', 'https://example.com/route11-map.jpg', 'https://example.com/route11-preview.mp4', NOW() - INTERVAL '5 days', NOW()),
('80000000-0000-0000-0000-000000000004', '20000000-0000-0000-0000-000000000002', '40000000-0000-0000-000000000002', '40000000-0000-0000-000000000001', 'Beverly Hills Shuttle', 15, 40, 2, 25, 4, false, '["Rodeo Drive", "Sunset Blvd"]', 'https://example.com/route12-map.jpg', 'https://example.com/route12-preview.mp4', NOW() - INTERVAL '20 days', NOW());

-- Insert sample schedules
INSERT INTO schedules (id, route_id, bus_id, departure_time, arrival_time, days_of_week, is_active, passenger_load_factor, cargo_load_factor, created_at, updated_at) VALUES
('90000000-0000-0000-0000-000000000001', '70000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000001', '08:00:00', '08:45:00', '{1,2,3,4,5}', true, 0.8, 0.6, NOW() - INTERVAL '20 days', NOW()),
('90000000-0000-0000-0000-000000000002', '70000000-0000-0000-0000-000000000001', '50000000-0000-0000-0000-000000000002', '09:00:00', '09:35:00', '{1,2,3,4,5}', true, 0.7, 0.5, NOW() - INTERVAL '18 days', NOW()),
('90000000-0000-0000-0000-000000000003', '70000000-0000-0000-0000-000000000002', '50000000-0000-0000-000000000003', '10:00:00', '10:35:00', '{1,2,3,4,5}', true, 0.9, 0.7, NOW() - INTERVAL '15 days', NOW()),
('90000000-0000-0000-0000-000000000004', '70000000-0000-0000-0000-000000000003', '50000000-0000-0000-000000000004', '14:00:00', '14:50:00', '{1,2,3,4,5}', true, 0.6, 0.8, NOW() - INTERVAL '12 days', NOW());

-- Insert sample transactions
INSERT INTO transactions (id, user_id, company_id, amount, type, category, description, metadata, created_at, updated_at) VALUES
('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 5000, 'income', 'Starting Capital', 'Initial game balance', '{"source": "game_start"}', NOW() - INTERVAL '30 days', NOW()),
('20000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000002', '20000000-0000-0000-0000-000000000002', 5000, 'income', 'Starting Capital', 'Initial game balance', '{"source": "game_start"}', NOW() - INTERVAL '15 days', NOW()),
('10000000-0000-0000-0000-000000000003', '00000000-0000-0000-000000000000001', '10000000-0000-0000-0000-000000000001', 25, 'ad_reward', 'Ad Reward', 'Watched rewarded advertisement', '{"ad_type": "rewarded", "platform": "android"}', NOW() - INTERVAL '2 days', NOW()),
('10000000-0000-0000-0000-000000000004', '00000000-0000-0000-000000000000001', '10000000-0000-0000-000000000001', 50, 'ad_reward', 'Ad Reward', 'Watched rewarded advertisement', '{"ad_type": "rewarded", "platform": "android"}', NOW() - INTERVAL '5 days', NOW()),
('10000000-0000-0000-0000-000000000005', '00000000-0000-0000-000000000000001', '10000000-0000-0000-000000000001', -250, 'expense', 'Bus Purchase', 'Purchased Mercedes-Benz Citaro', '{"bus_model": "Mercedes-Benz Citaro", "purchase_id": "bus001"}', NOW() - INTERVAL '10 days', NOW());

-- Insert sample media assets
INSERT INTO media_assets (id, entity_type, entity_id, asset_type, file_name, storage_path, url, thumbnail_url, file_size_bytes, mime_type, metadata, is_primary, created_at, updated_at) VALUES
('11000000-0000-0000-0000-000000000001', 'bus', '50000000-0000-0000-0000-000000000001', 'image', 'citaro-exterior.jpg', 'bus-images/citaro-exterior.jpg', 'https://example.com/bus-images/citaro-exterior.jpg', 'https://example.com/bus-images/citaro-exterior-thumb.jpg', 2048576, 'image/jpeg', '{"captured_at": "2024-01-15"}', true, NOW() - INTERVAL '25 days', NOW()),
('11000000-0000-0000-0000-000000000002', 'bus', '50000000-0000-0000-0000-000000000001', 'video', 'citaro-interior.mp4', 'bus-images/citaro-interior.mp4', 'https://example.com/bus-images/citaro-interior.mp4', 'https://example.com/bus-images/citaro-interior-thumb.jpg', 5242880, 'video/mp4', '{"duration": 120, "captured_at": "2024-01-15"}', false, NOW() - INTERVAL '25 days', NOW()),
('11000000-0000-0000-0000-000000000003', 'route', '70000000-0000-0000-0000-000000000001', 'image', 'nyc-brooklyn-map.jpg', 'route-images/nyc-brooklyn-map.jpg', 'https://example.com/route-images/nyc-brooklyn-map.jpg', 'https://example.com/route-images/nyc-brooklyn-map-thumb.jpg', 1048576, 'image/jpeg', '{"created_at": "2024-01-10"}', true, NOW() - INTERVAL '20 days', NOW()),
('11000000-0000-0000-0000-000000000004', 'route', '70000000-0000-0000-0000-000000000001', 'video', 'brookoklyn-tour-preview.mp4', 'route-images/brooklyn-tour-preview.mp4', 'https://example.com/route-images/brooklyn-tour-preview.mp4', 'https://example.com/route-images/brooklyn-tour-preview-thumb.jpg', 3145728, 'video/mp4', '{"duration": 60, "created_at": "2024-01-10"}', false, NOW() - INTERVAL '18 days', NOW());