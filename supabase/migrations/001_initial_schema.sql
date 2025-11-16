-- BusBoss Initial Database Schema
-- This migration creates all necessary tables for the bus simulation game

-- Users table for player profiles and authentication
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    username VARCHAR(50) UNIQUE,
    display_name VARCHAR(100),
    avatar_url TEXT,
    bbucks_balance INTEGER DEFAULT 0 CHECK (bbucks_balance >= 0),
    level INTEGER DEFAULT 1 CHECK (level >= 1),
    total_revenue BIGINT DEFAULT 0 CHECK (total_revenue >= 0),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    is_active BOOLEAN DEFAULT true
);

-- Companies table for bus company management
CREATE TABLE IF NOT EXISTS companies (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    owner_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    logo_url TEXT,
    headquarters_id UUID REFERENCES branches(id) ON DELETE SET NULL,
    total_offices INTEGER DEFAULT 1 CHECK (total_offices >= 1),
    total_buses INTEGER DEFAULT 0 CHECK (total_buses >= 0),
    total_routes INTEGER DEFAULT 0 CHECK (total_routes >= 0),
    level INTEGER DEFAULT 1 CHECK (level >= 1),
    achievements JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Branches table for office locations
CREATE TABLE IF NOT EXISTS branches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address TEXT,
    latitude DECIMAL(10, 8),
    longitude DECIMAL(11, 8),
    capacity INTEGER DEFAULT 50 CHECK (capacity > 0),
    level INTEGER DEFAULT 1 CHECK (level >= 1),
    upgrade_cost INTEGER DEFAULT 1000 CHECK (upgrade_cost > 0),
    daily_revenue BIGINT DEFAULT 0 CHECK (daily_revenue >= 0),
    total_revenue BIGINT DEFAULT 0 CHECK (total_revenue >= 0),
    is_headquarters BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Buses table for fleet management
CREATE TABLE IF NOT EXISTS buses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    branch_id UUID REFERENCES branches(id) ON DELETE SET NULL,
    model VARCHAR(100) NOT NULL,
    license_plate VARCHAR(20) UNIQUE,
    passenger_capacity INTEGER NOT NULL CHECK (passenger_capacity > 0),
    cargo_capacity_kg INTEGER DEFAULT 0 CHECK (cargo_capacity_kg >= 0),
    purchase_cost BIGINT NOT NULL CHECK (purchase_cost > 0),
    maintenance_cost INTEGER DEFAULT 100 CHECK (maintenance_cost >= 0),
    fuel_efficiency DECIMAL(3,2) DEFAULT 1.0 CHECK (fuel_efficiency > 0),
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'maintenance', 'retired')),
    current_route_id UUID REFERENCES routes(id) ON DELETE SET NULL,
    image_url TEXT,
    video_url TEXT,
    maintenance_last_at TIMESTAMP WITH TIME ZONE,
    maintenance_next_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Routes table for route management
CREATE TABLE IF NOT EXISTS routes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    origin_branch_id UUID REFERENCES branches(id) ON DELETE CASCADE,
    destination_branch_id UUID REFERENCES branches(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    distance_km INTEGER NOT NULL CHECK (distance_km > 0),
    estimated_time_minutes INTEGER NOT NULL CHECK (estimated_time_minutes > 0),
    difficulty_level INTEGER DEFAULT 1 CHECK (difficulty_level >= 1),
    base_fare INTEGER NOT NULL CHECK (base_fare > 0),
    cargo_fare_per_kg INTEGER DEFAULT 0 CHECK (cargo_fare_per_kg >= 0),
    is_active BOOLEAN DEFAULT true,
    popular_stops JSONB,
    map_image_url TEXT,
    video_preview_url TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_distance CHECK (distance_km > 0 AND distance_km <= 5000),
    CONSTRAINT valid_time CHECK (estimated_time_minutes > 0 AND estimated_time_minutes <= 1440)
);

-- Schedules table for timetables
CREATE TABLE IF NOT EXISTS schedules (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    route_id UUID REFERENCES routes(id) ON DELETE CASCADE,
    bus_id UUID REFERENCES buses(id) ON DELETE CASCADE,
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    days_of_week INTEGER[] NOT NULL CHECK (array_length(days_of_week, 1) > 0),
    is_active BOOLEAN DEFAULT true,
    passenger_load_factor DECIMAL(3,2) DEFAULT 0.8 CHECK (passenger_load_factor >= 0 AND passenger_load_factor <= 1),
    cargo_load_factor DECIMAL(3,2) DEFAULT 0.6 CHECK (cargo_load_factor >= 0 AND cargo_load_factor <= 1),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_time_range CHECK (arrival_time > departure_time)
);

-- Bookings table for passenger and cargo bookings
CREATE TABLE IF NOT EXISTS bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    route_id UUID REFERENCES routes(id) ON DELETE CASCADE,
    schedule_id UUID REFERENCES schedules(id) ON DELETE CASCADE,
    passenger_id UUID REFERENCES users(id) ON DELETE SET NULL,
    booking_type VARCHAR(20) DEFAULT 'passenger' CHECK (booking_type IN ('passenger', 'cargo', 'mixed')),
    passenger_count INTEGER DEFAULT 0 CHECK (passenger_count >= 0),
    cargo_weight_kg INTEGER DEFAULT 0 CHECK (cargo_weight_kg >= 0),
    total_fare INTEGER NOT NULL CHECK (total_fare >= 0),
    status VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'confirmed', 'in_progress', 'completed', 'cancelled')),
    booking_reference VARCHAR(20) UNIQUE NOT NULL,
    contact_info JSONB,
    special_requirements TEXT,
    confirmed_at TIMESTAMP WITH TIME ZONE,
    completed_at TIMESTAMP WITH TIME ZONE,
    cancelled_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_booking_type CHECK (
        (booking_type = 'passenger' AND passenger_count > 0) OR
        (booking_type = 'cargo' AND cargo_weight_kg > 0) OR
        (booking_type = 'mixed' AND passenger_count > 0 AND cargo_weight_kg > 0)
    )
);

-- Transactions table for BBucks transactions
CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    company_id UUID REFERENCES companies(id) ON DELETE CASCADE,
    amount INTEGER NOT NULL CHECK (amount != 0),
    type VARCHAR(20) NOT NULL CHECK (type IN ('income', 'expense', 'bonus', 'ad_reward', 'purchase')),
    category VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    reference_id UUID,
    metadata JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Media assets table for images and videos
CREATE TABLE IF NOT EXISTS media_assets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    entity_type VARCHAR(20) NOT NULL CHECK (entity_type IN ('bus', 'route', 'branch')),
    entity_id UUID NOT NULL,
    asset_type VARCHAR(10) NOT NULL CHECK (asset_type IN ('image', 'video')),
    file_name VARCHAR(255) NOT NULL,
    storage_path TEXT NOT NULL,
    url TEXT NOT NULL,
    thumbnail_url TEXT,
    file_size_bytes BIGINT NOT NULL CHECK (file_size_bytes > 0),
    mime_type VARCHAR(100) NOT NULL,
    metadata JSONB,
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    CONSTRAINT valid_file_size CHECK (file_size_bytes <= 10485760) -- 10MB max
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_companies_owner ON companies(owner_id);
CREATE INDEX IF NOT EXISTS idx_branches_company ON branches(company_id);
CREATE INDEX IF NOT EXISTS idx_branches_city ON branches(city);
CREATE INDEX IF NOT EXISTS idx_buses_company ON buses(company_id);
CREATE INDEX IF NOT EXISTS idx_buses_status ON buses(status);
CREATE INDEX IF NOT EXISTS idx_routes_company ON routes(company_id);
CREATE INDEX IF NOT EXISTS idx_routes_active ON routes(is_active);
CREATE INDEX IF NOT EXISTS idx_schedules_route ON schedules(route_id);
CREATE INDEX IF NOT EXISTS idx_schedules_bus ON schedules(bus_id);
CREATE INDEX IF NOT EXISTS idx_bookings_route ON bookings(route_id);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings(status);
CREATE INDEX IF NOT EXISTS idx_bookings_created ON bookings(created_at);
CREATE INDEX IF NOT EXISTS idx_transactions_user ON transactions(user_id);
CREATE INDEX IF NOT EXISTS idx_transactions_type ON transactions(type);
CREATE INDEX IF NOT EXISTS idx_transactions_created ON transactions(created_at);
CREATE INDEX IF NOT EXISTS idx_media_entity ON media_assets(entity_type, entity_id);
CREATE INDEX IF NOT EXISTS idx_media_type ON media_assets(asset_type);

-- Create triggers for automatic timestamp updates
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_companies_updated_at BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_branches_updated_at BEFORE UPDATE ON branches
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_buses_updated_at BEFORE UPDATE ON buses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_routes_updated_at BEFORE UPDATE ON routes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_schedules_updated_at BEFORE UPDATE ON schedules
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_bookings_updated_at BEFORE UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_transactions_updated_at BEFORE UPDATE ON transactions
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_media_assets_updated_at BEFORE UPDATE ON media_assets
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();