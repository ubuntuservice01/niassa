-- Migração Roadmap MotoGest - Itens 2, 3, 4, 5
-- Executar no SQL Editor do Supabase

-- 1. Tabela de Notificações (Item 3)
CREATE TABLE IF NOT EXISTS notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES auth.users(id), -- NULL para notificações globais
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT DEFAULT 'info', -- 'info', 'warning', 'danger', 'success'
    read BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2. Tabela de Infrações / Multas (Item 4)
CREATE TABLE IF NOT EXISTS infractions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    vehicle_plate TEXT NOT NULL,
    owner_name TEXT NOT NULL,
    vehicle_type TEXT DEFAULT 'Moto',
    infraction_type TEXT NOT NULL, -- 'Excesso de Velocidade', 'Livrete Expirado', etc.
    amount DECIMAL(12, 2) NOT NULL,
    status TEXT DEFAULT 'Pendente', -- 'Pendente', 'Pago', 'Anulado'
    administrative_post TEXT,
    fiscal_name TEXT, -- Nome do fiscal que aplicou
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 3. Tabela de Auditoria (Item 5)
CREATE TABLE IF NOT EXISTS audit_logs (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID,
    user_name TEXT,
    action TEXT NOT NULL, -- 'UPDATE', 'DELETE', 'STATUS_CHANGE'
    table_name TEXT NOT NULL,
    record_id TEXT NOT NULL,
    old_data JSONB,
    new_data JSONB,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 4. Adicionar colunas faltantes para o Mapa Fiscal (Item 2)
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS administrative_post TEXT;
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS incident_time TIME;
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS incident_date DATE;
ALTER TABLE vehicles ADD COLUMN IF NOT EXISTS status TEXT DEFAULT 'Ativo'; -- Para Roubo/Apreensão de carros

-- 5. Atualizar Transações para Auditoria
ALTER TABLE transactions ADD COLUMN IF NOT EXISTS performed_by TEXT;
ALTER TABLE transactions ADD COLUMN IF NOT EXISTS details JSONB;

-- RLS para as novas tabelas
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE infractions ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Acesso público total notifications" ON notifications FOR ALL USING (true);
CREATE POLICY "Acesso público total infractions" ON infractions FOR ALL USING (true);
CREATE POLICY "Acesso público total audit_logs" ON audit_logs FOR ALL USING (true);
