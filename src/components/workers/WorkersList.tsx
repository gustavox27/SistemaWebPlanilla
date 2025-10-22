import React, { useEffect, useState } from 'react';
import { supabase, Worker } from '../../lib/supabase';
import { useAuth } from '../../contexts/AuthContext';
import { Users, Plus, Edit2, Loader2, Search } from 'lucide-react';
import { WorkerForm } from './WorkerForm';

export const WorkersList: React.FC = () => {
  const { user } = useAuth();
  const [workers, setWorkers] = useState<Worker[]>([]);
  const [filteredWorkers, setFilteredWorkers] = useState<Worker[]>([]);
  const [loading, setLoading] = useState(true);
  const [showForm, setShowForm] = useState(false);
  const [selectedWorker, setSelectedWorker] = useState<Worker | undefined>();
  const [searchTerm, setSearchTerm] = useState('');

  const loadWorkers = async () => {
    try {
      let query = supabase
        .from('workers')
        .select('*')
        .eq('is_active', true)
        .order('created_at', { ascending: false });

      if (user?.role === 'rrhh' && user.company_id) {
        query = query.eq('company_id', user.company_id);
      }

      const { data, error } = await query;

      if (error) throw error;
      setWorkers(data || []);
      setFilteredWorkers(data || []);
    } catch (error) {
      console.error('Error loading workers:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadWorkers();
  }, [user]);

  useEffect(() => {
    const filtered = workers.filter((worker) => {
      const fullName = `${worker.nombres} ${worker.apellido_paterno} ${worker.apellido_materno}`.toLowerCase();
      const search = searchTerm.toLowerCase();
      return fullName.includes(search) || worker.dni.includes(search) || worker.cargo.toLowerCase().includes(search);
    });
    setFilteredWorkers(filtered);
  }, [searchTerm, workers]);

  const handleSuccess = () => {
    setShowForm(false);
    setSelectedWorker(undefined);
    loadWorkers();
  };

  const handleEdit = (worker: Worker) => {
    setSelectedWorker(worker);
    setShowForm(true);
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
            {selectedWorker ? 'Editar Trabajador' : 'Nuevo Trabajador'}
          </h2>
          <button
            onClick={() => {
              setShowForm(false);
              setSelectedWorker(undefined);
            }}
            className="text-slate-600 hover:text-slate-800 font-medium"
          >
            Cancelar
          </button>
        </div>
        <div className="bg-white rounded-xl shadow-sm p-6">
          <WorkerForm onSuccess={handleSuccess} worker={selectedWorker} />
        </div>
      </div>
    );
  }

  return (
    <div>
      <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-6">
        <h2 className="text-2xl font-bold text-slate-800">Trabajadores</h2>
        <button
          onClick={() => setShowForm(true)}
          className="bg-slate-800 hover:bg-slate-900 text-white px-4 py-2 rounded-lg transition-colors flex items-center gap-2"
        >
          <Plus className="w-5 h-5" />
          Nuevo Trabajador
        </button>
      </div>

      <div className="bg-white rounded-xl shadow-sm p-6 mb-6">
        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-5 h-5 text-slate-400" />
          <input
            type="text"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            placeholder="Buscar por nombre, DNI o cargo..."
            className="w-full pl-10 pr-4 py-2 border border-slate-300 rounded-lg focus:ring-2 focus:ring-slate-500 focus:border-transparent outline-none"
          />
        </div>
      </div>

      {filteredWorkers.length === 0 ? (
        <div className="bg-white rounded-xl shadow-sm p-12 text-center">
          <Users className="w-16 h-16 text-slate-300 mx-auto mb-4" />
          <h3 className="text-lg font-medium text-slate-800 mb-2">
            {searchTerm ? 'No se encontraron resultados' : 'No hay trabajadores registrados'}
          </h3>
          <p className="text-slate-600 mb-6">
            {searchTerm ? 'Intenta con otros términos de búsqueda' : 'Comienza agregando tu primer trabajador'}
          </p>
          {!searchTerm && (
            <button
              onClick={() => setShowForm(true)}
              className="bg-slate-800 hover:bg-slate-900 text-white px-6 py-2 rounded-lg transition-colors inline-flex items-center gap-2"
            >
              <Plus className="w-5 h-5" />
              Agregar Trabajador
            </button>
          )}
        </div>
      ) : (
        <div className="bg-white rounded-xl shadow-sm overflow-hidden">
          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-50 border-b border-slate-200">
                <tr>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">DNI</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Nombre Completo</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Cargo</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Área</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Tipo Contrato</th>
                  <th className="text-left px-6 py-4 text-sm font-semibold text-slate-700">Salario</th>
                  <th className="text-center px-6 py-4 text-sm font-semibold text-slate-700">Acciones</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-200">
                {filteredWorkers.map((worker) => (
                  <tr key={worker.id} className="hover:bg-slate-50 transition-colors">
                    <td className="px-6 py-4 text-sm text-slate-800">{worker.dni}</td>
                    <td className="px-6 py-4">
                      <div>
                        <p className="text-sm font-medium text-slate-800">
                          {worker.nombres} {worker.apellido_paterno} {worker.apellido_materno}
                        </p>
                        <p className="text-xs text-slate-600">{worker.email}</p>
                      </div>
                    </td>
                    <td className="px-6 py-4 text-sm text-slate-800">{worker.cargo}</td>
                    <td className="px-6 py-4 text-sm text-slate-800">{worker.area}</td>
                    <td className="px-6 py-4">
                      <span className="inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-slate-100 text-slate-800 capitalize">
                        {worker.tipo_contrato.replace('_', ' ')}
                      </span>
                    </td>
                    <td className="px-6 py-4 text-sm text-slate-800">
                      S/ {worker.salario_base.toLocaleString('es-PE', { minimumFractionDigits: 2 })}
                    </td>
                    <td className="px-6 py-4 text-center">
                      <button
                        onClick={() => handleEdit(worker)}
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
