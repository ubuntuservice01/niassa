-- Migração para expandir o perfil do utilizador com dados profissionais e preferências
ALTER TABLE public.profiles 
ADD COLUMN IF NOT EXISTS phone TEXT,
ADD COLUMN IF NOT EXISTS department TEXT,
ADD COLUMN IF NOT EXISTS employee_id TEXT,
ADD COLUMN IF NOT EXISTS avatar_url TEXT,
ADD COLUMN IF NOT EXISTS language TEXT DEFAULT 'pt',
ADD COLUMN IF NOT EXISTS dark_mode BOOLEAN DEFAULT false,
ADD COLUMN IF NOT EXISTS recent_activity JSONB DEFAULT '[]'::jsonb;

-- Comentários para documentação
COMMENT ON COLUMN profiles.phone IS 'Telefone de contacto do funcionário';
COMMENT ON COLUMN profiles.department IS 'Departamento municipal onde o funcionário actua';
COMMENT ON COLUMN profiles.employee_id IS 'Número de identificação interna do funcionário';
COMMENT ON COLUMN profiles.avatar_url IS 'URL da foto de perfil guardada no storage';
COMMENT ON COLUMN profiles.language IS 'Idioma preferido da interface (pt/en)';
COMMENT ON COLUMN profiles.dark_mode IS 'Estado do modo escuro';
COMMENT ON COLUMN profiles.recent_activity IS 'Log das últimas acções do utilizador';
