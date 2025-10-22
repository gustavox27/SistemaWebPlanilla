import React, { useState } from 'react';
import { AuthProvider, useAuth } from './contexts/AuthContext';
import { LoginForm } from './components/auth/LoginForm';
import { DashboardLayout } from './components/layout/DashboardLayout';
import { ProfessionalDashboard } from './components/dashboard/ProfessionalDashboard';
import { CompaniesList } from './components/companies/CompaniesList';
import { WorkersList } from './components/workers/WorkersList';
import { AttendanceList } from './components/attendance/AttendanceList';
import { Loader2 } from 'lucide-react';

const AppContent: React.FC = () => {
  const { session, user, loading } = useAuth();
  const [currentView, setCurrentView] = useState('dashboard');

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-slate-50">
        <Loader2 className="w-8 h-8 animate-spin text-slate-600" />
      </div>
    );
  }

  if (!session || !user) {
    return <LoginForm />;
  }

  const renderView = () => {
    switch (currentView) {
      case 'dashboard':
        return <ProfessionalDashboard />;
      case 'companies':
        return <CompaniesList />;
      case 'workers':
        return <WorkersList />;
      case 'attendance':
      case 'my-attendance':
        return <AttendanceList />;
      default:
        return <ProfessionalDashboard />;
    }
  };

  return (
    <DashboardLayout currentView={currentView} onViewChange={setCurrentView}>
      {renderView()}
    </DashboardLayout>
  );
};

function App() {
  return (
    <AuthProvider>
      <AppContent />
    </AuthProvider>
  );
}

export default App;
