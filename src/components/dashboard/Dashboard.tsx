import React, { useEffect, useState } from 'react';
import { supabase } from '../../lib/supabase';
import { useAuth } from '../../contexts/AuthContext';
import { Users, ClipboardList, Building2, TrendingUp, Loader2 } from 'lucide-react';

interface Stats {
  totalWorkers: number;
  activeWorkers: number;
  todayAttendance: number;
  totalCompanies: number;
}

export const Dashboard: React.FC = () => {
  const { user } = useAuth();
  const [stats, setStats] = useState<Stats>({
    totalWorkers: 0,
    activeWorkers: 0,
    todayAttendance: 0,
    totalCompanies: 0,
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    loadStats();
  }, [user]);

  const loadStats = async () => {
    try {
      const today = new Date().toISOString().split('T')[0];

      if (user?.role === 'admin') {
        const [workersResult, companiesResult, attendanceResult] = await Promise.all([
          supabase.from('workers').select('id, is_active', { count: 'exact', head: true }),
          supabase.from('companies').select('id', { count: 'exact', head: true }),
          supabase.from('attendance_records').select('id', { count: 'exact', head: true }).eq('fecha', today),
        ]);

        setStats({
          totalWorkers: workersResult.count || 0,
          activeWorkers: workersResult.count || 0,
          todayAttendance: attendanceResult.count || 0,
          totalCompanies: companiesResult.count || 0,
        });
      } else if (user?.role === 'rrhh' && user.company_id) {
        const [workersResult, attendanceResult] = await Promise.all([
          supabase
            .from('workers')
            .select('id, is_active', { count: 'exact', head: true })
            .eq('company_id', user.company_id),
          supabase
            .from('attendance_records')
            .select('id, worker_id', { count: 'exact', head: true })
            .eq('fecha', today),
        ]);

        setStats({
          totalWorkers: workersResult.count || 0,
          activeWorkers: workersResult.count || 0,
          todayAttendance: attendanceResult.count || 0,
          totalCompanies: 1,
        });
      }
    } catch (error) {
      console.error('Error loading stats:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center py-12">
        <Loader2 className="w-8 h-8 animate-spin text-slate-600" />
      </div>
    );
  }

  const cards = [
    {
      title: 'Total Trabajadores',
      value: stats.totalWorkers,
      icon: Users,
      color: 'bg-blue-500',
      visible: ['admin', 'rrhh'].includes(user?.role || ''),
    },
    {
      title: 'Trabajadores Activos',
      value: stats.activeWorkers,
      icon: TrendingUp,
      color: 'bg-green-500',
      visible: ['admin', 'rrhh'].includes(user?.role || ''),
    },
    {
      title: 'Asistencias Hoy',
      value: stats.todayAttendance,
      icon: ClipboardList,
      color: 'bg-orange-500',
      visible: ['admin', 'rrhh'].includes(user?.role || ''),
    },
    {
      title: 'Empresas',
      value: stats.totalCompanies,
      icon: Building2,
      color: 'bg-slate-700',
      visible: user?.role === 'admin',
    },
  ];

  return (
    <div>
      <div className="mb-8">
        <h2 className="text-2xl font-bold text-slate-800 mb-2">Panel Principal</h2>
        <p className="text-slate-600">Bienvenido, {user?.full_name}</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        {cards
          .filter((card) => card.visible)
          .map((card, index) => {
            const Icon = card.icon;
            return (
              <div key={index} className="bg-white rounded-xl shadow-sm p-6 hover:shadow-md transition-shadow">
                <div className="flex items-center justify-between mb-4">
                  <div className={`w-12 h-12 ${card.color} rounded-lg flex items-center justify-center`}>
                    <Icon className="w-6 h-6 text-white" />
                  </div>
                </div>
                <p className="text-sm text-slate-600 mb-1">{card.title}</p>
                <p className="text-3xl font-bold text-slate-800">{card.value}</p>
              </div>
            );
          })}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl shadow-sm p-6">
          <h3 className="text-lg font-semibold text-slate-800 mb-4">Nuestro Equipo</h3>
          <div className="rounded-lg overflow-hidden mb-4">
            <img
              src="/ImagenDeLosTrabajadores.jpg"
              alt="Equipo de S&M Contadores"
              className="w-full h-64 object-cover"
            />
          </div>
          <p className="text-sm text-slate-600">
            Un equipo comprometido con la excelencia en servicios contables y de planilla.
          </p>
        </div>

        <div className="bg-white rounded-xl shadow-sm p-6">
          <h3 className="text-lg font-semibold text-slate-800 mb-4">Trabajadora del Mes</h3>
          <div className="rounded-lg overflow-hidden mb-4">
            <img
              src="/TrabajadoraDelMes.jpg"
              alt="Trabajadora del Mes"
              className="w-full h-64 object-cover"
            />
          </div>
          <p className="text-sm text-slate-600">
            Reconocimiento a la dedicación y excelente desempeño en el equipo.
          </p>
        </div>
      </div>
    </div>
  );
};
