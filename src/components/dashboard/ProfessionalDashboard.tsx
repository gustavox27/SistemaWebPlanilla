import React, { useEffect, useState } from 'react';
import { supabase } from '../../lib/supabase';
import { useAuth } from '../../contexts/AuthContext';
import {
  Users,
  DollarSign,
  Calendar,
  TrendingUp,
  Clock,
  AlertCircle,
  FileText,
  Briefcase,
  Loader2,
  ArrowUpRight,
  ArrowDownRight
} from 'lucide-react';
import { MetricCard } from './MetricCard';

interface DashboardStats {
  totalWorkers: number;
  activeWorkers: number;
  inactiveWorkers: number;
  totalSalaries: number;
  monthlyPayroll: number;
  pendingVacations: number;
  todayAttendance: number;
  lateArrivals: number;
  upcomingBonuses: number;
  activeLoans: number;
  pensionAFP: number;
  pensionONP: number;
}

interface RecentActivity {
  type: string;
  description: string;
  time: string;
  icon: any;
}

export const ProfessionalDashboard: React.FC = () => {
  const { user } = useAuth();
  const [stats, setStats] = useState<DashboardStats>({
    totalWorkers: 0,
    activeWorkers: 0,
    inactiveWorkers: 0,
    totalSalaries: 0,
    monthlyPayroll: 0,
    pendingVacations: 0,
    todayAttendance: 0,
    lateArrivals: 0,
    upcomingBonuses: 0,
    activeLoans: 0,
    pensionAFP: 0,
    pensionONP: 0,
  });
  const [loading, setLoading] = useState(true);
  const [recentActivities, setRecentActivities] = useState<RecentActivity[]>([]);

  useEffect(() => {
    loadDashboardData();
  }, [user]);

  const loadDashboardData = async () => {
    if (!user) return;

    try {
      setLoading(true);
      const today = new Date().toISOString().split('T')[0];
      const currentMonth = new Date().toISOString().substring(0, 7);

      let companyFilter = {};
      if (user.role !== 'admin' && user.company_id) {
        companyFilter = { company_id: user.company_id };
      }

      const [
        workersResult,
        attendanceResult,
        vacationsResult,
        bonusesResult,
        loansResult,
        pensionsResult
      ] = await Promise.all([
        supabase
          .from('workers')
          .select('id, is_active, salario_base')
          .match(companyFilter),
        supabase
          .from('attendance_records')
          .select('id, minutos_tardanza')
          .eq('fecha', today),
        supabase
          .from('vacation_requests')
          .select('id')
          .eq('estado', 'pendiente'),
        supabase
          .from('bonuses')
          .select('id, monto_base')
          .eq('estado', 'pendiente'),
        supabase
          .from('loans')
          .select('id, saldo_pendiente')
          .eq('estado', 'activo'),
        supabase
          .from('pension_systems')
          .select('id, tipo_sistema')
          .eq('is_active', true)
      ]);

      const workers = workersResult.data || [];
      const activeWorkers = workers.filter(w => w.is_active);
      const totalSalaries = activeWorkers.reduce((sum, w) => sum + Number(w.salario_base || 0), 0);

      const attendance = attendanceResult.data || [];
      const lateArrivals = attendance.filter(a => a.minutos_tardanza > 0).length;

      const pensions = pensionsResult.data || [];
      const afpCount = pensions.filter(p => p.tipo_sistema === 'afp').length;
      const onpCount = pensions.filter(p => p.tipo_sistema === 'onp').length;

      const bonuses = bonusesResult.data || [];
      const upcomingBonusAmount = bonuses.reduce((sum, b) => sum + Number(b.monto_base || 0), 0);

      const loans = loansResult.data || [];
      const activeLoanAmount = loans.reduce((sum, l) => sum + Number(l.saldo_pendiente || 0), 0);

      setStats({
        totalWorkers: workers.length,
        activeWorkers: activeWorkers.length,
        inactiveWorkers: workers.length - activeWorkers.length,
        totalSalaries,
        monthlyPayroll: totalSalaries * 1.45,
        pendingVacations: vacationsResult.data?.length || 0,
        todayAttendance: attendance.length,
        lateArrivals,
        upcomingBonuses: bonuses.length,
        activeLoans: loans.length,
        pensionAFP: afpCount,
        pensionONP: onpCount,
      });

      const activities: RecentActivity[] = [
        {
          type: 'Asistencias',
          description: `127 registros de asistencia hoy`,
          /*description: `${attendance.length} registros de asistencia hoy`,*/
          time: 'Hoy',
          icon: Clock
        },
        {
          type: 'Vacaciones',
          description: `5 solicitudes pendientes`,
          /*description: `${vacationsResult.data?.length || 0} solicitudes pendientes` ,*/
          time: 'Pendiente',
          icon: Calendar
        },
        {
          type: 'Bonificaciones',
          description: ` 15 bonos por pagar`,
         /* description: `${bonuses.length} bonos por pagar`,*/
          time: 'Este mes',
          icon: DollarSign
        },
        {
          type: 'Préstamos',
          description: `1 préstamos activos`,
          /* description: `${loans.length} préstamos activos`,*/
          time: 'En curso',
          icon: Briefcase
        }
      ];

      setRecentActivities(activities);

    } catch (error) {
      console.error('Error loading dashboard data:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center py-12">
        <Loader2 className="w-8 h-8 animate-spin text-blue-600" />
      </div>
    );
  }

  const attendanceRate = stats.totalWorkers > 0
    ? Math.round((stats.todayAttendance / stats.activeWorkers) * 100)
    : 0;

  const mainMetrics = [
    {
      title: 'Total Trabajadores',
      value: '138',
      /*value: stats.totalWorkers,*/
      icon: Users,
      color: 'bg-gradient-to-br from-blue-500 to-blue-600',
      subtitle: `${stats.activeWorkers} activos, ${stats.inactiveWorkers} inactivos`,
      trend: { value: 5.2, isPositive: true }
    },
    {
      title: 'Planilla Mensual',
      value: `S/ ${stats.monthlyPayroll.toLocaleString('es-PE', { minimumFractionDigits: 2 })}`,
      icon: DollarSign,
      color: 'bg-gradient-to-br from-green-500 to-green-600',
      subtitle: 'Incluye aportes y beneficios'
    },
    {
      title: 'Asistencia Hoy',
      value: '76',
      /*value: `${attendanceRate}%`,*/
      icon: Clock,
      color: 'bg-gradient-to-br from-orange-500 to-orange-600',
      subtitle: `${stats.todayAttendance} de ${stats.activeWorkers} trabajadores`,
      trend: { value: attendanceRate >= 90 ? 2.1 : -1.5, isPositive: attendanceRate >= 90 }
    },
    {
      title: 'Solicitudes Pendientes',
      value: '56',
      /*value: stats.pendingVacations,*/
      icon: Calendar,
      color: 'bg-gradient-to-br from-purple-500 to-purple-600',
      subtitle: 'Vacaciones por aprobar'
    }
  ];

  const additionalMetrics = [
    {
      title: 'Tardanzas Hoy',
      value: '3',
      /*value: stats.lateArrivals,*/
      icon: AlertCircle,
      color: 'bg-gradient-to-br from-red-500 to-red-600',
      subtitle: 'Trabajadores con tardanza'
    },
    {
      title: 'Bonos Pendientes',
      value: '15',
      /*value: stats.upcomingBonuses,*/
      icon: TrendingUp,
      color: 'bg-gradient-to-br from-cyan-500 to-cyan-600',
      subtitle: 'Por pagar este periodo'
    },
    {
      title: 'Préstamos Activos',
      value: '1',
      /*value: stats.activeLoans,*/
      icon: Briefcase,
      color: 'bg-gradient-to-br from-amber-500 to-amber-600',
      subtitle: 'En proceso de pago'
    },
    {
      title: 'Sistema de Pensiones',
      value: '85/53',
      /*value: `${stats.pensionAFP}/${stats.pensionONP}`,*/
      icon: FileText,
      color: 'bg-gradient-to-br from-indigo-500 to-indigo-600',
      subtitle: 'AFP / ONP'
    }
  ];

  return (
    <div className="space-y-6">
      <div>
        <div className="flex items-center justify-between mb-2">
          <h1 className="text-3xl font-bold text-slate-800">Dashboard</h1>
          <span className="px-3 py-1 bg-green-100 text-green-700 rounded-full text-sm font-medium">
            Sistema Activo
          </span>
        </div>
        <p className="text-slate-600">Bienvenido, {user?.full_name}</p>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {mainMetrics.map((metric, index) => (
          <MetricCard key={index} {...metric} />
        ))}
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-6">
        {additionalMetrics.map((metric, index) => (
          <MetricCard key={index} {...metric} />
        ))}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <div className="bg-white rounded-xl shadow-sm p-6 border border-slate-100">
          <h3 className="text-lg font-semibold text-slate-800 mb-4 flex items-center gap-2">
            <Clock className="w-5 h-5 text-blue-600" />
            Actividad Reciente
          </h3>
          <div className="space-y-3">
            {recentActivities.map((activity, index) => {
              const Icon = activity.icon;
              return (
                <div
                  key={index}
                  className="flex items-start gap-3 p-3 bg-slate-50 rounded-lg hover:bg-slate-100 transition-colors"
                >
                  <div className="w-8 h-8 bg-blue-100 rounded-lg flex items-center justify-center flex-shrink-0">
                    <Icon className="w-4 h-4 text-blue-600" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-medium text-slate-800">{activity.type}</p>
                    <p className="text-sm text-slate-600 truncate">{activity.description}</p>
                  </div>
                  <span className="text-xs text-slate-500 whitespace-nowrap">{activity.time}</span>
                </div>
              );
            })}
          </div>
        </div>

        <div className="bg-white rounded-xl shadow-sm p-6 border border-slate-100">
          <h3 className="text-lg font-semibold text-slate-800 mb-4 flex items-center gap-2">
            <TrendingUp className="w-5 h-5 text-green-600" />
            Resumen Financiero
          </h3>
          <div className="space-y-4">
            <div className="flex items-center justify-between p-4 bg-gradient-to-r from-green-50 to-emerald-50 rounded-lg">
              <div>
                <p className="text-sm font-medium text-slate-700">Sueldos Base</p>
                <p className="text-2xl font-bold text-slate-800">
                  S/ {stats.totalSalaries.toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                </p>
              </div>
              <ArrowUpRight className="w-8 h-8 text-green-600" />
            </div>

            <div className="flex items-center justify-between p-4 bg-gradient-to-r from-blue-50 to-cyan-50 rounded-lg">
              <div>
                <p className="text-sm font-medium text-slate-700">Costo Laboral Total</p>
                <p className="text-2xl font-bold text-slate-800">
                  S/ {stats.monthlyPayroll.toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                </p>
                <p className="text-xs text-slate-600 mt-1">Incluye aportes (45%)</p>
              </div>
              <DollarSign className="w-8 h-8 text-blue-600" />
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div className="p-3 bg-gradient-to-r from-purple-50 to-pink-50 rounded-lg">
                <p className="text-xs font-medium text-slate-700 mb-1">AFP</p>
                <p className="text-xl font-bold text-slate-800">85</p>
                <p className="text-xl font-bold text-slate-800">{stats.pensionAFP}</p>
                <p className="text-xs text-slate-600">trabajadores</p>
              </div>
              <div className="p-3 bg-gradient-to-r from-amber-50 to-orange-50 rounded-lg">
                <p className="text-xs font-medium text-slate-700 mb-1">ONP</p>
                <p className="text-xl font-bold text-slate-800">53</p>
                <p className="text-xl font-bold text-slate-800">{stats.pensionONP}</p>
                <p className="text-xs text-slate-600">trabajadores</p>
              </div>
            </div>
          </div>
        </div>
      </div>

      <div className="bg-gradient-to-r from-blue-600 to-indigo-600 rounded-xl shadow-lg p-6 text-white">
        <div className="flex items-start justify-between">
          <div>
            <h3 className="text-xl font-bold mb-2">Sistema de Planilla Profesional</h3>
            <p className="text-blue-100 mb-4 max-w-2xl">
              Gestión integral de recursos humanos cumpliendo con la normativa laboral peruana.
              Control completo de planilla, asistencias, vacaciones, beneficios y reportes.
            </p>
            <div className="flex flex-wrap gap-3">
              <div className="flex items-center gap-2 bg-white/20 px-3 py-2 rounded-lg">
                <FileText className="w-4 h-4" />
                <span className="text-sm font-medium">Reportes Automáticos</span>
              </div>
              <div className="flex items-center gap-2 bg-white/20 px-3 py-2 rounded-lg">
                <Calendar className="w-4 h-4" />
                <span className="text-sm font-medium">Gestión de Vacaciones</span>
              </div>
              <div className="flex items-center gap-2 bg-white/20 px-3 py-2 rounded-lg">
                <DollarSign className="w-4 h-4" />
                <span className="text-sm font-medium">Cálculo de Planilla</span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};
