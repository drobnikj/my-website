import { useState, useEffect, useCallback } from 'react';
import { adminFetch, setAdminKey, AdminApiError } from '../api/admin';
import './AdminPage.css';
import DestinationsManager from '../components/admin/DestinationsManager';
import PhotosManager from '../components/admin/PhotosManager';

type Tab = 'destinations' | 'photos';

export default function AdminPage() {
  const [activeTab, setActiveTab] = useState<Tab>('destinations');

  const [auth, setAuth] = useState<'checking' | 'ok' | 'required'>('checking');
  const [key, setKey] = useState('');
  const [error, setError] = useState<string | null>(null);

  const checkAccess = useCallback(
    () =>
      adminFetch('/admin/photos')
        .then(() => {
          setError(null);
          setAuth('ok');
        })
        .catch((err) => {
          const unauthorized = err instanceof AdminApiError && err.status === 401;
          setError(unauthorized ? null : String(err.message));
          setAuth('required');
          return unauthorized;
        }),
    [],
  );

  useEffect(() => {
    checkAccess();
  }, [checkAccess]);

  const handleLogin = async (e: React.FormEvent) => {
    e.preventDefault();
    setAdminKey(key.trim());
    if (await checkAccess()) setError('Wrong API key');
  };

  if (auth !== 'ok') {
    return (
      <div className="admin-page">
        {auth === 'required' && (
          <form className="destination-form" onSubmit={handleLogin}>
            <div className="form-field">
              <label htmlFor="api-key">Admin API key</label>
              <input id="api-key" type="password" value={key} onChange={(e) => setKey(e.target.value)} required />
            </div>
            {error && <div className="error-message">⚠️ {error}</div>}
            <div className="form-actions">
              <button type="submit" className="btn btn-primary">Sign in</button>
            </div>
          </form>
        )}
      </div>
    );
  }

  return (
    <div className="admin-page">
      <div className="admin-header">
        <h1>✈️ Admin Panel</h1>
        <p className="admin-subtitle">Manage destinations and photos</p>
      </div>

      <div className="admin-tabs">
        <button
          className={`admin-tab ${activeTab === 'destinations' ? 'active' : ''}`}
          onClick={() => setActiveTab('destinations')}
        >
          🗺️ Destinations
        </button>
        <button
          className={`admin-tab ${activeTab === 'photos' ? 'active' : ''}`}
          onClick={() => setActiveTab('photos')}
        >
          📸 Photos
        </button>
      </div>

      <div className="admin-content">
        {activeTab === 'destinations' && <DestinationsManager />}
        {activeTab === 'photos' && <PhotosManager />}
      </div>
    </div>
  );
}
