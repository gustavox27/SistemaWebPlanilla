import { createClient } from 'npm:@supabase/supabase-js@2.57.4';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Client-Info, Apikey',
};

Deno.serve(async (req: Request) => {
  if (req.method === 'OPTIONS') {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    
    const supabase = createClient(supabaseUrl, supabaseServiceKey, {
      auth: {
        autoRefreshToken: false,
        persistSession: false,
      },
    });

    const companyResult = await supabase
      .from('companies')
      .select('id')
      .eq('ruc', '20123456789')
      .maybeSingle();

    if (companyResult.error || !companyResult.data) {
      throw new Error('Company not found');
    }

    const companyId = companyResult.data.id;

    const existingUser = await supabase.auth.admin.listUsers();
    const adminExists = existingUser.data.users.some(
      (u) => u.email === 'admin@symcontadores.com'
    );

    if (adminExists) {
      return new Response(
        JSON.stringify({ message: 'Admin user already exists', success: true }),
        {
          headers: {
            ...corsHeaders,
            'Content-Type': 'application/json',
          },
        }
      );
    }

    const { data: authData, error: authError } = await supabase.auth.admin.createUser({
      email: 'admin@symcontadores.com',
      password: 'Admin123!',
      email_confirm: true,
      user_metadata: {
        full_name: 'Administrador del Sistema',
      },
    });

    if (authError) throw authError;
    if (!authData.user) throw new Error('Failed to create user');

    const { error: profileError } = await supabase.from('users').insert({
      id: authData.user.id,
      email: 'admin@symcontadores.com',
      full_name: 'Administrador del Sistema',
      role: 'admin',
      company_id: companyId,
      is_active: true,
    });

    if (profileError) throw profileError;

    return new Response(
      JSON.stringify({
        message: 'Admin user created successfully',
        success: true,
        user: {
          id: authData.user.id,
          email: authData.user.email,
        },
      }),
      {
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({
        error: error.message,
        success: false,
      }),
      {
        status: 400,
        headers: {
          ...corsHeaders,
          'Content-Type': 'application/json',
        },
      }
    );
  }
});