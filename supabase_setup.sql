-- =============================================
-- CAR GALLERY MANAGEMENT SYSTEM - SUPABASE SETUP
-- Run this in Supabase SQL Editor
-- =============================================

-- Drop existing tables
DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS cars;

-- =============================================
-- 1. CARS TABLE
-- =============================================
CREATE TABLE cars (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    brand TEXT NOT NULL,
    model TEXT NOT NULL,
    year INTEGER NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    description TEXT DEFAULT '',
    engine TEXT DEFAULT '',
    horsepower INTEGER DEFAULT 0,
    transmission TEXT DEFAULT 'Automatic',
    fuel_type TEXT DEFAULT 'Gasoline',
    image_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

ALTER TABLE cars ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public read cars" ON cars FOR SELECT TO anon, authenticated USING (true);
CREATE POLICY "Allow public insert cars" ON cars FOR INSERT TO anon, authenticated WITH CHECK (true);
CREATE POLICY "Allow public update cars" ON cars FOR UPDATE TO anon, authenticated USING (true);
CREATE POLICY "Allow public delete cars" ON cars FOR DELETE TO anon, authenticated USING (true);

-- =============================================
-- 2. STORAGE POLICIES (for car images)
-- =============================================
DROP POLICY IF EXISTS "Allow public uploads" ON storage.objects;
DROP POLICY IF EXISTS "Allow public read" ON storage.objects;
DROP POLICY IF EXISTS "Allow public update" ON storage.objects;
DROP POLICY IF EXISTS "Allow public delete" ON storage.objects;

CREATE POLICY "Allow public uploads" ON storage.objects FOR INSERT TO anon, authenticated WITH CHECK (bucket_id = 'image');
CREATE POLICY "Allow public read" ON storage.objects FOR SELECT TO anon, authenticated USING (bucket_id = 'image');
CREATE POLICY "Allow public update" ON storage.objects FOR UPDATE TO anon, authenticated USING (bucket_id = 'image');
CREATE POLICY "Allow public delete" ON storage.objects FOR DELETE TO anon, authenticated USING (bucket_id = 'image');

-- =============================================
-- 3. SAMPLE DATA - 2025 Latest Cars
-- =============================================
INSERT INTO cars (brand, model, year, price, description, engine, horsepower, transmission, fuel_type, image_url) VALUES
('Toyota', 'GR Supra', 2025, 58250.00, 'The legendary sports car returns with turbocharged power and precision handling. Features updated styling and enhanced performance.', '3.0L Twin-Scroll Turbo I6', 382, 'Automatic', 'Gasoline', 'https://images.unsplash.com/photo-1626668893632-6f3a4466d22f?w=800'),
('Ford', 'Mustang Dark Horse', 2025, 60920.00, 'The most powerful 5.0L Mustang ever with track-focused performance and aggressive styling.', '5.0L Coyote V8', 500, 'Manual', 'Gasoline', 'https://images.unsplash.com/photo-1584345604476-8ec5f82d661f?w=800'),
('BMW', 'M4 Competition', 2025, 82900.00, 'High-performance luxury coupe with aggressive styling and track-ready capabilities.', '3.0L Twin-Turbo I6', 523, 'Automatic', 'Gasoline', 'https://images.unsplash.com/photo-1617531653332-bd46c24f2068?w=800'),
('Porsche', '911 Carrera', 2025, 115000.00, 'The iconic sports car redefined with cutting-edge technology and timeless design.', '3.0L Twin-Turbo Flat-6', 394, 'Automatic', 'Gasoline', 'https://images.unsplash.com/photo-1614162692292-7ac56d7f373e?w=800'),
('Tesla', 'Model S Plaid', 2025, 89990.00, 'The quickest production car ever made with tri-motor all-wheel drive.', 'Tri Motor Electric', 1020, 'Automatic', 'Electric', 'https://images.unsplash.com/photo-1617788138017-80ad40651399?w=800'),
('Chevrolet', 'Corvette Z06', 2025, 115865.00, 'Track-focused supercar with a flat-plane crank V8 that revs to 8600 RPM.', '5.5L Flat-Plane V8', 670, 'Automatic', 'Gasoline', 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?w=800'),
('Mercedes-AMG', 'GT 63', 2025, 142000.00, 'Handcrafted AMG performance meets luxury grand touring excellence.', '4.0L V8 Biturbo', 577, 'Automatic', 'Gasoline', 'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?w=800'),
('Lamborghini', 'Huracan Tecnica', 2025, 238000.00, 'Rear-wheel drive perfection with naturally aspirated V10 power.', '5.2L V10', 631, 'Automatic', 'Gasoline', 'https://images.unsplash.com/photo-1544636331-e26879cd4d9b?w=800');
