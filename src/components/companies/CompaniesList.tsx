import React, { useEffect, useState } from 'react';
import { supabase, Company } from '../../lib/supabase';
import { Building2, Plus, Edit2, Loader2 } from 'lucide-react';
import { CompanyForm } from './CompanyForm';

export const CompaniesList: React.FC = () => {
  const [companies, setCompanies] = useState<Company[]>([]);
  const [loading, setLoading] = useState(true);
  const [showForm, setShowForm] = useState(false);
  const [selectedCompany, setSelectedCompany] = useState<Company | undefined>();

  const loadCompanies = async () => {
    try {
      const { data, error } = await supabase
        .from('companies')
        .select('*')
        .order('created_at', { ascending: false });

      if (error) throw error;
      setCompanies(data || []);
    } catch (error) {
      console.error('Error loading companies:', error);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadCompanies();
  }, []);

  const handleSuccess = () => {
    setShowForm(false);
    setSelectedCompany(undefined);
    loadCompanies();
  };

  const handleEdit = (company: Company) => {
    setSelectedCompany(company);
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
            {selectedCompany ? 'Editar Empresa' : 'Nueva Empresa'}
          </h2>
          <button
            onClick={() => {
              setShowForm(false);
              setSelectedCompany(undefined);
            }}
            className="text-slate-600 hover:text-slate-800 font-medium"
          >
            Cancelar
          </button>
        </div>
        <div className="bg-white rounded-xl shadow-sm p-6">
          <CompanyForm onSuccess={handleSuccess} company={selectedCompany} />
        </div>
      </div>
    );
  }

  return (
    <div>
      <div className="flex items-center justify-between mb-6">
        <h2 className="text-2xl font-bold text-slate-800">Empresas</h2>
        <button
          onClick={() => setShowForm(true)}
          className="bg-slate-800 hover:bg-slate-900 text-white px-4 py-2 rounded-lg transition-colors flex items-center gap-2"
        >
          <Plus className="w-5 h-5" />
          Nueva Empresa
        </button>
      </div>

      {companies.length === 0 ? (
        <div className="bg-white rounded-xl shadow-sm p-12 text-center">
          <Building2 className="w-16 h-16 text-slate-300 mx-auto mb-4" />
          <h3 className="text-lg font-medium text-slate-800 mb-2">No hay empresas registradas</h3>
          <p className="text-slate-600 mb-6">Comienza agregando tu primera empresa</p>
          <button
            onClick={() => setShowForm(true)}
            className="bg-slate-800 hover:bg-slate-900 text-white px-6 py-2 rounded-lg transition-colors inline-flex items-center gap-2"
          >
            <Plus className="w-5 h-5" />
            Agregar Empresa
          </button>
        </div>
      ) : (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
          {companies.map((company) => (
            <div key={company.id} className="bg-white rounded-xl shadow-sm p-6 hover:shadow-md transition-shadow">
              <div className="flex items-start justify-between mb-4">
                <div className="flex items-center gap-3">
                  <div className="w-12 h-12 bg-slate-100 rounded-lg flex items-center justify-center">
                    <Building2 className="w-6 h-6 text-slate-600" />
                  </div>
                  <div>
                    <h3 className="font-semibold text-slate-800">{company.nombre_comercial}</h3>
                    <p className="text-sm text-slate-600">RUC: {company.ruc}</p>
                  </div>
                </div>
                <button
                  onClick={() => handleEdit(company)}
                  className="p-2 text-slate-600 hover:bg-slate-100 rounded-lg transition-colors"
                >
                  <Edit2 className="w-5 h-5" />
                </button>
              </div>
              <div className="space-y-2 text-sm">
                <p className="text-slate-600">
                  <span className="font-medium">Razón Social:</span> {company.razon_social}
                </p>
                <p className="text-slate-600">
                  <span className="font-medium">Dirección:</span> {company.direccion}
                </p>
                <p className="text-slate-600">
                  <span className="font-medium">Teléfono:</span> {company.telefono}
                </p>
                <p className="text-slate-600">
                  <span className="font-medium">Email:</span> {company.email}
                </p>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
};
