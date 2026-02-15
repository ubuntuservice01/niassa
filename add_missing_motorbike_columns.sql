-- Adicionar colunas em falta na tabela motorbikes para evitar perda de dados
-- Executar no Editor SQL do Supabase

ALTER TABLE IF EXISTS public.motorbikes 
ADD COLUMN IF NOT EXISTS ano INTEGER,
ADD COLUMN IF NOT EXISTS combustivel TEXT DEFAULT 'Gasolina',
ADD COLUMN IF NOT EXISTS contacto_alternativo TEXT,
ADD COLUMN IF NOT EXISTS tipo_documento TEXT DEFAULT 'BI',
ADD COLUMN IF NOT EXISTS numero_documento TEXT,
ADD COLUMN IF NOT EXISTS doc_proprietario_url TEXT,
ADD COLUMN IF NOT EXISTS doc_livrete_url TEXT,
ADD COLUMN IF NOT EXISTS foto_frontal_url TEXT,
ADD COLUMN IF NOT EXISTS foto_lateral_url TEXT,
ADD COLUMN IF NOT EXISTS foto_traseira_url TEXT,
ADD COLUMN IF NOT EXISTS nome_mototaxista TEXT,
ADD COLUMN IF NOT EXISTS contacto_mototaxista TEXT,
ADD COLUMN IF NOT EXISTS carta_conducao TEXT,
ADD COLUMN IF NOT EXISTS zona_actuacao TEXT,
ADD COLUMN IF NOT EXISTS foto_mototaxista_url TEXT,
ADD COLUMN IF NOT EXISTS nome_estafeta TEXT,
ADD COLUMN IF NOT EXISTS contacto_estafeta TEXT,
ADD COLUMN IF NOT EXISTS empresa TEXT,
ADD COLUMN IF NOT EXISTS foto_estafeta_url TEXT,
ADD COLUMN IF NOT EXISTS observacoes TEXT;

-- Garantir que os nomes das colunas existentes estão correctos (snake_case)
-- Algumas vezes o sistema usa abreviações.
DO $$ 
BEGIN
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='motorbikes' AND column_name='family_contact') THEN
        ALTER TABLE public.motorbikes ADD COLUMN family_contact TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='motorbikes' AND column_name='other_users') THEN
        ALTER TABLE public.motorbikes ADD COLUMN other_users TEXT;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_name='motorbikes' AND column_name='license_number') THEN
        ALTER TABLE public.motorbikes ADD COLUMN license_number TEXT;
    END IF;
END $$;
