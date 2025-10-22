import React, { useState, useEffect } from 'react';
import { supabase, Worker, AttendanceRecord } from '../../lib/supabase';
import { useAuth } from '../../contexts/AuthContext';
import { Loader2, Save, Clock } from 'lucide-react';

interface AttendanceFormProps {
  onSuccess: () => void;
  attendance?: AttendanceRecord & { worker?: Worker };
}

export const AttendanceForm: React.FC<AttendanceFormProps> = ({ onSuccess, attendance }) => {
  const { user } = useAuth();
  const [workers, setWorkers] = useState<Worker[]>([]);
  const [formData, setFormData] = useState({
    worker_id: attendance?.worker_id || '',
    fecha: attendance?.fecha || new Date().toISOString().split('T')[0],
    hora_entrada: attendance?.hora_entrada || '',
    hora_salida: attendance?.hora_salida || '',
    tipo_registro: attendance?.tipo_registro || 'normal',
    observaciones: attendance?.observaciones || '',
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  useEffect(() => {
    loadWorkers();
  }, [user]);

  const loadWorkers = async () => {
    try {
      let query = supabase
        .from('workers')
        .select('*')
        .eq('is_active', true)
        .order('apellido_paterno');

      if (user?.role === 'rrhh' && user.company_id) {
        query = query.eq('company_id', user.company_id);
      }

      const { data, error } = await query;

      if (error) throw error;
      setWorkers(data || []);
    } catch (error) {
      console.error('Error loading workers:', error);
    }
  };

  const calculateHours = (entrada: string, salida: string): number => {
    if (!entrada || !salida) return 0;

    const [entradaHours, entradaMinutes] = entrada.split(':').map(Number);
    const [salidaHours, salidaMinutes] = salida.split(':').map(Number);

    const entradaTotalMinutes = entradaHours * 60 + entradaMinutes;
    const salidaTotalMinutes = salidaHours * 60 + salidaMinutes;

    const diffMinutes = salidaTotalMinutes - entradaTotalMinutes;
    return Math.max(0, diffMinutes / 60);
  };

  const calculateTardanza = (entrada: string): number => {
    if (!entrada) return 0;

    const [hours, minutes] = entrada.split(':').map(Number);
    const horaIngreso = 9;

    if (hours > horaIngreso || (hours === horaIngreso && minutes > 0)) {
      const totalMinutes = hours * 60 + minutes;
      const expectedMinutes = horaIngreso * 60;
      return totalMinutes - expectedMinutes;
    }

    return 0;
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError('');
    setLoading(true);

    try {
      const horasTrabajadas = calculateHours(formData.hora_entrada, formData.hora_salida);
      const minutosTardanza = calculateTardanza(formData.hora_entrada);

      const dataToSave = {
        ...formData,
        horas_trabajadas: formData.tipo_registro === 'normal' ? horasTrabajadas : null,
        minutos_tardanza: formData.tipo_registro === 'normal' ? minutosTardanza : 0,
        hora_entrada: formData.tipo_registro === 'normal' ? formData.hora_entrada : null,
        hora_salida: formData.tipo_registro === 'normal' ? formData.hora_salida : null,
      };

      if (attendance) {
        const { error } = await supabase
          .from('attendance_records')
          .update({ ...dataToSave, updated_at: new Date().toISOString() })
          .eq('id', attendance.id);

        if (error) throw error;
      } else {
        const { error } = await supabase
          .from('attendance_records')
          .insert([dataToSave]);

        if (error) throw error;
      }

      onSuccess();
    } catch (err: any) {
      setError(err.message || 'Error al guardar la asistencia');
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit} className="space-y-6">
      {error && (
        <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-lg text-sm">
          {error}
        </div>
      )}

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div>
          <label className="block text-sm font-medium text-slate-700 mb-2">
            Trabajador <span className="text-red-500">*</span>
          </label>
          <select
            value={formData.worker_id}
            onChange={(e) => setFormData({ ...formData, worker_id: e.target.value })}
            className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
            required
            disabled={!!attendance}
          >
            <option value="">Seleccionar trabajador</option>
            {workers.map((worker) => (
              <option key={worker.id} value={worker.id}>
                {worker.apellido_paterno} {worker.apellido_materno}, {worker.nombres} - {worker.dni}
              </option>
            ))}
          </select>
        </div>

        <div>
          <label className="block text-sm font-medium text-slate-700 mb-2">
            Fecha <span className="text-red-500">*</span>
          </label>
          <input
            type="date"
            value={formData.fecha}
            onChange={(e) => setFormData({ ...formData, fecha: e.target.value })}
            className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
            required
            disabled={!!attendance}
          />
        </div>

        <div>
          <label className="block text-sm font-medium text-slate-700 mb-2">
            Tipo de Registro <span className="text-red-500">*</span>
          </label>
          <select
            value={formData.tipo_registro}
            onChange={(e) => setFormData({ ...formData, tipo_registro: e.target.value as any })}
            className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
            required
          >
            <option value="normal">Normal</option>
            <option value="falta">Falta</option>
            <option value="licencia">Licencia</option>
            <option value="vacaciones">Vacaciones</option>
          </select>
        </div>

        {formData.tipo_registro === 'normal' && (
          <>
            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">
                Hora de Entrada <span className="text-red-500">*</span>
              </label>
              <input
                type="time"
                value={formData.hora_entrada}
                onChange={(e) => setFormData({ ...formData, hora_entrada: e.target.value })}
                className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
                required
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-slate-700 mb-2">
                Hora de Salida <span className="text-red-500">*</span>
              </label>
              <input
                type="time"
                value={formData.hora_salida}
                onChange={(e) => setFormData({ ...formData, hora_salida: e.target.value })}
                className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
                required
              />
            </div>
          </>
        )}

        <div className="md:col-span-2">
          <label className="block text-sm font-medium text-slate-700 mb-2">
            Observaciones
          </label>
          <textarea
            value={formData.observaciones}
            onChange={(e) => setFormData({ ...formData, observaciones: e.target.value })}
            className="w-full px-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
            rows={3}
            placeholder="Comentarios adicionales..."
          />
        </div>
      </div>

      {formData.tipo_registro === 'normal' && formData.hora_entrada && formData.hora_salida && (
        <div className="bg-slate-50 p-4 rounded-lg">
          <div className="flex items-center gap-2 mb-2">
            <Clock className="w-5 h-5 text-slate-600" />
            <h3 className="font-semibold text-slate-800">Resumen</h3>
          </div>
          <div className="grid grid-cols-2 gap-4 text-sm">
            <div>
              <p className="text-slate-600">Horas trabajadas:</p>
              <p className="font-semibold text-slate-800">
                {calculateHours(formData.hora_entrada, formData.hora_salida).toFixed(2)} horas
              </p>
            </div>
            <div>
              <p className="text-slate-600">Minutos de tardanza:</p>
              <p className="font-semibold text-slate-800">
                {calculateTardanza(formData.hora_entrada)} minutos
              </p>
            </div>
          </div>
        </div>
      )}

      <div className="flex justify-end gap-3">
        <button
          type="submit"
          disabled={loading}
          className="bg-slate-800 hover:bg-slate-900 text-white px-6 py-2 rounded-lg transition-colors flex items-center gap-2 disabled:opacity-50"
        >
          {loading ? (
            <>
              <Loader2 className="w-5 h-5 animate-spin" />
              Guardando...
            </>
          ) : (
            <>
              <Save className="w-5 h-5" />
              Guardar
            </>
          )}
        </button>
      </div>
    </form>
  );
};
