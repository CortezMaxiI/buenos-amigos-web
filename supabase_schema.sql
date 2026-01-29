-- =====================================================
-- BUENOS AMIGOS - Supabase PostgreSQL Schema
-- Migration from Firebase Firestore
-- =====================================================
-- Run this script in Supabase SQL Editor
-- =====================================================

-- Enable UUID extension (usually already enabled in Supabase)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- REPORTS TABLE (Lost/Found Animals)
-- =====================================================
CREATE TABLE IF NOT EXISTS reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Report Type
    report_type TEXT NOT NULL CHECK (report_type IN ('lost', 'found')),
    
    -- Animal Info
    animal_name TEXT NOT NULL,
    animal_type TEXT NOT NULL CHECK (animal_type IN ('dog', 'cat', 'bird', 'rabbit', 'other')),
    breed TEXT,
    age TEXT CHECK (age IN ('puppy', 'young', 'adult', 'senior', NULL)),
    size TEXT CHECK (size IN ('small', 'medium', 'large', 'xlarge', NULL)),
    gender TEXT CHECK (gender IN ('male', 'female', NULL)),
    
    -- Physical Description
    color TEXT,
    marks TEXT,
    photos TEXT[], -- Array of base64 or URLs
    
    -- Location & Time
    location TEXT,
    coordinates JSONB, -- { "lat": number, "lng": number }
    date DATE,
    time TIME,
    circumstances TEXT,
    
    -- Reward
    reward TEXT DEFAULT 'no' CHECK (reward IN ('yes', 'no')),
    reward_amount TEXT,
    
    -- Contact
    contact_name TEXT NOT NULL,
    phone TEXT NOT NULL,
    email TEXT,
    additional_info TEXT,
    
    -- Metadata
    status TEXT DEFAULT 'pending' CHECK (status IN ('pending', 'active', 'found', 'closed')),
    views INTEGER DEFAULT 0,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Index for common queries
CREATE INDEX IF NOT EXISTS idx_reports_status ON reports(status);
CREATE INDEX IF NOT EXISTS idx_reports_type ON reports(report_type);
CREATE INDEX IF NOT EXISTS idx_reports_animal_type ON reports(animal_type);
CREATE INDEX IF NOT EXISTS idx_reports_created_at ON reports(created_at DESC);

-- =====================================================
-- ADOPTIONS TABLE (Animals for Adoption)
-- =====================================================
CREATE TABLE IF NOT EXISTS adoptions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Animal Info
    name TEXT NOT NULL,
    animal_type TEXT NOT NULL CHECK (animal_type IN ('dog', 'cat', 'bird', 'other')),
    breed TEXT,
    age TEXT CHECK (age IN ('puppy', 'young', 'adult', 'senior', NULL)),
    size TEXT CHECK (size IN ('small', 'medium', 'large', 'xlarge', NULL)),
    gender TEXT CHECK (gender IN ('male', 'female', NULL)),
    
    -- Description
    story TEXT,
    personality TEXT,
    requirements TEXT,
    
    -- Health Status
    vaccinated TEXT DEFAULT 'unknown' CHECK (vaccinated IN ('yes', 'no', 'unknown')),
    sterilized TEXT DEFAULT 'unknown' CHECK (sterilized IN ('yes', 'no', 'unknown')),
    
    -- Contact & Media
    contact TEXT NOT NULL,
    photos TEXT[], -- Array of base64 or URLs
    
    -- Metadata
    status TEXT DEFAULT 'available' CHECK (status IN ('available', 'pending', 'adopted')),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Index for common queries
CREATE INDEX IF NOT EXISTS idx_adoptions_status ON adoptions(status);
CREATE INDEX IF NOT EXISTS idx_adoptions_animal_type ON adoptions(animal_type);
CREATE INDEX IF NOT EXISTS idx_adoptions_created_at ON adoptions(created_at DESC);

-- =====================================================
-- SHELTERS TABLE (Shelters & Foster Homes)
-- =====================================================
CREATE TABLE IF NOT EXISTS shelters (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    
    -- Type & Identity
    type TEXT NOT NULL CHECK (type IN ('refuge', 'home', 'organization')),
    name TEXT NOT NULL,
    
    -- Contact Info
    contact_person TEXT,
    phone TEXT NOT NULL,
    email TEXT NOT NULL,
    
    -- Location
    address TEXT,
    coordinates JSONB, -- { "lat": number, "lng": number }
    
    -- Capacity & Experience
    capacity TEXT,
    experience TEXT CHECK (experience IN ('beginner', 'intermediate', 'expert', NULL)),
    
    -- Services offered (array)
    services TEXT[], -- ['adoption', 'temporary', 'emergency', 'sterilization', 'veterinary', 'education']
    
    -- Additional Info
    preferences TEXT,
    description TEXT,
    photos TEXT[],
    
    -- Metadata
    status TEXT DEFAULT 'active' CHECK (status IN ('active', 'pending', 'inactive')),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- Index for common queries
CREATE INDEX IF NOT EXISTS idx_shelters_status ON shelters(status);
CREATE INDEX IF NOT EXISTS idx_shelters_type ON shelters(type);

-- =====================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- =====================================================

-- Enable RLS on all tables
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE adoptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE shelters ENABLE ROW LEVEL SECURITY;

-- =====================================================
-- PUBLIC READ ACCESS (Anyone can view)
-- =====================================================
CREATE POLICY "Public read reports" 
    ON reports 
    FOR SELECT 
    USING (true);

CREATE POLICY "Public read adoptions" 
    ON adoptions 
    FOR SELECT 
    USING (true);

CREATE POLICY "Public read shelters" 
    ON shelters 
    FOR SELECT 
    USING (true);

-- =====================================================
-- ANONYMOUS INSERT ACCESS (Forms can submit)
-- =====================================================
CREATE POLICY "Anon insert reports" 
    ON reports 
    FOR INSERT 
    WITH CHECK (true);

CREATE POLICY "Anon insert adoptions" 
    ON adoptions 
    FOR INSERT 
    WITH CHECK (true);

CREATE POLICY "Anon insert shelters" 
    ON shelters 
    FOR INSERT 
    WITH CHECK (true);

-- =====================================================
-- STORAGE BUCKET (Run this separately in Storage settings)
-- =====================================================
-- 1. Go to Storage in Supabase Dashboard
-- 2. Create a new bucket called "pet-images"
-- 3. Set it to Public
-- 4. Add policy: Allow anonymous uploads

-- =====================================================
-- DONE! Your database is ready for Buenos Amigos
-- =====================================================
