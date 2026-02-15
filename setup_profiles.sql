-- 1. CRIAR TABELA DE PERFIS COM OS NOVOS CARGOS
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID REFERENCES auth.users ON DELETE CASCADE PRIMARY KEY,
  full_name TEXT,
  role TEXT CHECK (role IN ('Administrador', 'Secretária', 'Técnico', 'Fiscal', 'Relator')) DEFAULT 'Técnico',
  active BOOLEAN DEFAULT true,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. HABILITAR SEGURANÇA (RLS)
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- 3. POLÍTICAS DE ACESSO
-- Limpar políticas antigas se existirem
DROP POLICY IF EXISTS "Perfis visíveis para todos os autenticados" ON public.profiles;
DROP POLICY IF EXISTS "Usuários e Admins podem atualizar perfis" ON public.profiles;
DROP POLICY IF EXISTS "Apenas Admins gerenciam perfis" ON public.profiles;

-- Criar novas políticas
CREATE POLICY "Perfis visíveis para todos os autenticados" 
ON public.profiles FOR SELECT 
TO authenticated 
USING (true);

-- Apenas o próprio usuário ou um Administrador pode atualizar o perfil
CREATE POLICY "Usuários e Admins podem atualizar perfis" 
ON public.profiles FOR UPDATE 
TO authenticated 
USING (
  auth.uid() = id OR 
  EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Administrador')
);

-- Apenas Administradores podem inserir ou apagar perfis manualmente
CREATE POLICY "Apenas Admins gerenciam perfis" 
ON public.profiles FOR ALL
TO authenticated
USING (EXISTS (SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Administrador'));

-- 4. GATILHO PARA CRIAÇÃO AUTOMÁTICA DE PERFIL
-- Esta função cria o perfil sempre que alguém se regista no Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name, role)
  VALUES (new.id, new.raw_user_meta_data->>'full_name', 'Técnico');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Ativar o gatilho
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- 5. TRANSFORMAR O USUÁRIO ATUAL EM ADMINISTRADOR (EXECUTAR DEPOIS DE LOGAR)
-- Substitua 'SEU_EMAIL_AQUI' pelo seu e-mail de login para garantir que você seja o mestre.
-- UPDATE public.profiles 
-- SET role = 'Administrador' 
-- WHERE id IN (SELECT id FROM auth.users WHERE email = 'SEU_EMAIL_AQUI');

-- INFO: Para ver o seu ID de Administrador atual, use:
-- SELECT id, email FROM auth.users;
