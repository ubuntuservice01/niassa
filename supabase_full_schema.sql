-- Migração Completa MotoGest - V2 (Produção)

-- Extensões
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Tabela de Motorizadas
CREATE TABLE IF NOT EXISTS motorbikes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    owner TEXT NOT NULL,
    brand TEXT NOT NULL,
    plate TEXT UNIQUE,
    status TEXT DEFAULT 'Activa',
    chassis TEXT NOT NULL,
    bairro TEXT,
    province TEXT,
    district TEXT,
    municipio TEXT,
    color TEXT,
    purpose TEXT,
    registration_date TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    contact TEXT,
    family_contact TEXT,
    other_users TEXT,
    license_number TEXT,
    photo_url TEXT,
    driver_photo_url TEXT,
    amount DECIMAL(12, 2),
    administrative_post TEXT,
    incident_time TIME,
    incident_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabela de Veículos (IAV)
CREATE TABLE IF NOT EXISTS vehicles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    plate TEXT UNIQUE NOT NULL,
    brand TEXT NOT NULL,
    owner TEXT NOT NULL,
    iav_status TEXT DEFAULT 'Válido',
    expiry_date DATE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabela de Configurações do Sistema
CREATE TABLE IF NOT EXISTS app_settings (
    id TEXT PRIMARY KEY DEFAULT 'global_config',
    iav_fee DECIMAL(12, 2) DEFAULT 500.00,
    municipality_name TEXT DEFAULT 'Massengere',
    system_name TEXT DEFAULT 'MotoGest',
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. Tabela de Perfis de Usuários (Integrado com Auth do Supabase)
CREATE TABLE IF NOT EXISTS profiles (
    id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
    full_name TEXT,
    role TEXT CHECK (role IN ('Administrador', 'Técnico', 'Fiscal')) DEFAULT 'Técnico',
    active BOOLEAN DEFAULT true,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 5. Registro de Transações (IAV / Taxas)
CREATE TABLE IF NOT EXISTS transactions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    type TEXT NOT NULL,
    amount DECIMAL(12, 2) NOT NULL,
    plate TEXT,
    owner TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- POLÍTICAS DE SEGURANÇA (RLS) - Liberando Acesso Público para Desenvolvimento
-- Em produção real, estas seriam mais restritas vinculando ao 'auth.uid()'

ALTER TABLE motorbikes ENABLE ROW LEVEL SECURITY;
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE app_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE transactions ENABLE ROW LEVEL SECURITY;

-- Exemplo de política para permitir tudo (Acesso Público Total)
CREATE POLICY "Acesso público total motorbikes" ON motorbikes FOR ALL USING (true);
CREATE POLICY "Acesso público total vehicles" ON vehicles FOR ALL USING (true);
CREATE POLICY "Acesso público total settings" ON app_settings FOR ALL USING (true);
CREATE POLICY "Acesso público total profiles" ON profiles FOR ALL USING (true);
CREATE POLICY "Acesso público total transactions" ON transactions FOR ALL USING (true);

-- Dados Iniciais de Configuração
INSERT INTO app_settings (id, iav_fee, municipality_name) 
VALUES ('global_config', 500.00, 'Massengere')
ON CONFLICT (id) DO NOTHING;
