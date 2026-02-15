-- Tabela para gerir pedidos de alteração sensíveis que requerem aprovação
-- Executar no Editor SQL do Supabase

CREATE TABLE IF NOT EXISTS public.edit_requests (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    target_id UUID NOT NULL, -- ID do veículo ou item
    target_table TEXT NOT NULL, -- 'motorbikes'
    requester_id UUID REFERENCES auth.users(id),
    requester_name TEXT,
    original_data JSONB NOT NULL,
    requested_data JSONB NOT NULL,
    reason TEXT,
    status TEXT DEFAULT 'Pendente', -- 'Pendente', 'Aprovado', 'Rejeitado'
    approver_id UUID REFERENCES auth.users(id),
    approver_name TEXT,
    rejection_reason TEXT,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- Políticas de segurança (RLS)
ALTER TABLE public.edit_requests ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Utilizadores podem ver seus próprios pedidos" ON public.edit_requests
    FOR SELECT USING (auth.uid() = requester_id OR EXISTS (
        SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Administrador'
    ));

CREATE POLICY "Qualquer utilizador autenticado pode criar pedidos" ON public.edit_requests
    FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Apenas Admins podem atualizar pedidos" ON public.edit_requests
    FOR UPDATE USING (EXISTS (
        SELECT 1 FROM public.profiles WHERE id = auth.uid() AND role = 'Administrador'
    ));
