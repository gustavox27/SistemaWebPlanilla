import React, { useEffect, useState } from 'react';
import { supabase, AttendanceRecord, Worker } from '../../lib/supabase';
import { useAuth } from '../../contexts/AuthContext';
import { ClipboardList, Plus, Edit2, Loader2, Calendar, Download } from 'lucide-react';
import { AttendanceForm } from './AttendanceForm';

type AttendanceWithWorker = AttendanceRecord & { worker?: Worker };

export const AttendanceList: React.FC = () => {
  const { user } = useAuth();
  const [attendance, setAttendance] = useState<AttendanceWithWorker[]>([]);
  const [loading, setLoading] = useState(true);
  const [showForm, setShowForm] = useState(false);
  const [selectedAttendance, setSelectedAttendance] = useState<AttendanceWithWorker | undefined>();
  const [selectedMonth, setSelectedMonth] = useState(new Date().toISOString().slice(0, 7));

  const loadAttendance = async () => {
    try {
      const startDate = `${selectedMonth}-01`;
      const endDate = new Date(selectedMonth + '-01');
      endDate.setMonth(endDate.getMonth() + 1);
      const endDateStr = endDate.toISOString().split('T')[0];

      let query = supabase
        .from('attendance_records')
        .select(`
          *,
          worker:workers(*)
        `)
        .gte('fecha', startDate)
        .lt('fecha', endDateStr)
        .order('fecha', { ascending: false });

      if (user?.role === 'rrhh' && user.company_id) {
        query = query.eq('workers.company_id', user.company_id);
      }

      const { data, error } = await query;

      if (error) throw error;

      const formattedData = (data || []).map((record: any) => ({
        ...record,
        worker: Array.isArray(record.worker) ? record.worker[0] : record.worker
      }));

      setAttendance(formattedData);
    } catch (error) {
      console.error('Error loading attendance:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadAttendance();
  }, [user, selectedMonth]);

  const handleSuccess = () => {
    setShowForm(false);
    setSelectedAttendance(undefined);
    loadAttendance();
  };

  const handleEdit = (record: AttendanceWithWorker) => {
    setSelectedAttendance(record);
    setShowForm(true);
  };

  const getTipoRegistroLabel = (tipo: string) => {
    const labels: Record<string, string> = {
      normal: 'Normal',
      falta: 'Falta',
      licencia: 'Licencia',
      vacaciones: 'Vacaciones'
    };
    return labels[tipo] || tipo;
  };

  const getTipoRegistroColor = (tipo: string) => {
    const colors: Record<string, string> = {
      normal: 'bg-green-100 text-green-800',
      falta: 'bg-red-100 text-red-800',
      licencia: 'bg-yellow-100 text-yellow-800',
      vacaciones: 'bg-blue-100 text-blue-800'
    };
    return colors[tipo] || 'bg-slate-100 text-slate-800';
  };

  const formatDate = (dateStr: string) => {
    const date = new Date(dateStr + 'T00:00:00');
    return date.toLocaleDateString('es-PE', {
      weekday: 'short',
      year: 'numeric',
      month: 'short',
      day: 'numeric'
    });
  };

  if (loading) {
    return (
      <div className="flex items-center justify-center py-12">
        <Loader2 className="w-8 h-8 animate-spin text-slate-600" />
      </div>
    );
  }

  if (showForm) {
    return (
      <div>
        <div className="flex items-center justify-between mb-6">
          <h2 className="text-2xl font-bold text-slate-800">
            {selectedAttendance ? 'Editar Asistencia' : 'Registrar Asistencia'}
          </h2>
          <button
            onClick={() => {
              setShowForm(false);
              setSelectedAttendance(undefined);
            }}
            className="text-slate-600 hover:text-slate-800 font-medium"
          >
            Cancelar
          </button>
        </div>
        <div className="bg-white rounded-xl shadow-sm p-6">
          <AttendanceForm onSuccess={handleSuccess} attendance={selectedAttendance} />
        </div>
      </div>
    );
  }

  return (
    <div>
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <h2 className="text-2xl font-bold text-slate-800">Asistencias</h2>
        <div className="flex items-center gap-3">
          <div className="flex items-center gap-2">
            <Calendar className="w-5 h-5 text-slate-600" />
            <input
              type="month"
              value={selectedMonth}
              onChange={(e) => setSelectedMonth(e.target.value)}
              className="px-3 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
            />
          </div>
          <button
            onClick={() => setShowForm(true)}
            className="bg-slate-800 hover:bg-slate-900 text-white px-4 py-2 rounded-lg transition-colors flex items-center gap-2"
          >
            <Plus className="w-5 h-5" />
            Registrar
          </button>
        </div>
      </div>

      {attendance.length === 0 ? (
        <div className="bg-white rounded-xl shadow-sm p-12 text-center">
          <ClipboardList className="w-16 h-16 text-slate-300 mx-auto mb-4" />
          <h3 className="text-lg font-medium text-slate-800 mb-2">No hay registros de asistencia</h3>
          <p className="text-slate-600 mb-6">Comienza registrando la asistencia de tus trabajadores</p>
          <button
            onClick={() => setShowForm(true)}
            className="bg-slate-800 hover:bg-slate-900 text-white px-6 py-2 rounded-lg transition-colors inline-flex items-center gap-2"
          >
            <Plus className="w-5 h-5" />
            Registrar Asistencia
          </button>
        </div>
      ) : (
        <div className="bg-white rounded-xl shadow-sm overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50 border-b border-slate-200">
                <tr>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Fecha</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Trabajador</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Tipo</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Entrada</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Salida</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Horas</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Tardanza</th>
                  <th className="text-center px-6 py-4 text-sm font-semibold text-slate-700">Acciones</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-200">
                {attendance.map((record) => (
                  <tr key={record.id} className="hover:bg-slate-50 transition-colors">
                    <td className="px-6 py-4 text-sm text-slate-800">
                      {formatDate(record.fecha)}
                    </td>
                    <td className="px-6 py-4">
                      <div>
                        <p className="text-sm font-medium text-slate-800">
                          {record.worker?.apellido_paterno} {record.worker?.apellido_materno}, {record.worker?.nombres}
                        </p>
                        <p className="text-xs text-slate-600">{record.worker?.dni}</p>
                      </div>
                    </td>
                    <td className="px-6 py-4">
                      <span className={`inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium ${getTipoRegistroColor(record.tipo_registro)}`}>
                        {getTipoRegistroLabel(record.tipo_registro)}
                      </span>
                    </td>
                    <td className="px-6 py-4 text-sm text-slate-800">
                      {record.hora_entrada || '-'}
                    </td>
                    <td className="px-6 py-4 text-sm text-slate-800">
                      {record.hora_salida || '-'}
                    </td>
                    <td className="px-6 py-4 text-sm text-slate-800">
                      {record.horas_trabajadas ? `${record.horas_trabajadas.toFixed(2)}h` : '-'}
                    </td>
                    <td className="px-6 py-4 text-sm">
                      {record.minutos_tardanza > 0 ? (
                        <span className="text-red-600 font-medium">{record.minutos_tardanza} min</span>
                      ) : (
                        <span className="text-slate-600">-</span>
                      )}
                    </td>
                    <td className="px-6 py-4 text-center">
                      <button
                        onClick={() => handleEdit(record)}
                        className="inline-flex items-center justify-center p-2 text-slate-600 hover:bg-slate-100 rounded-lg transition-colors"
                      >
                        <Edit2 className="w-4 h-4" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      )}
    </div>
  );
};
