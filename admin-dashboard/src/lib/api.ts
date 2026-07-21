import axios from 'axios';

const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8000/api/v1';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

api.interceptors.request.use(
  (config) => {
    if (typeof window !== 'undefined') {
      const token = localStorage.getItem('access_token');
      if (token) {
        config.headers.Authorization = `Bearer ${token}`;
      }
    }
    return config;
  },
  (error) => Promise.reject(error)
);

api.interceptors.response.use(
  (response) => response,
  async (error) => {
    const originalRequest = error.config;

    if (error.response?.status === 401 && !originalRequest._retry) {
      originalRequest._retry = true;

      try {
        const refreshToken = localStorage.getItem('refresh_token');
        if (!refreshToken) throw new Error('No refresh token');

        const response = await axios.post(`${API_BASE_URL}/accounts/token/refresh/`, {
          refresh: refreshToken,
        });

        const { access } = response.data;
        localStorage.setItem('access_token', access);
        if (response.data.refresh) {
          localStorage.setItem('refresh_token', response.data.refresh);
        }

        originalRequest.headers.Authorization = `Bearer ${access}`;
        return api(originalRequest);
      } catch {
        localStorage.removeItem('access_token');
        localStorage.removeItem('refresh_token');
        localStorage.removeItem('user');
        window.location.href = '/login';
        return Promise.reject(error);
      }
    }

    return Promise.reject(error);
  }
);

export const authAPI = {
  login: (username: string, password: string) =>
    api.post('/accounts/login/', { username, password }),
  logout: () => api.post('/accounts/logout/'),
  getProfile: () => api.get('/accounts/profile/'),
  changePassword: (data: { old_password: string; new_password: string }) =>
    api.post('/accounts/change-password/', data),
};

export const vehiclesAPI = {
  list: (params?: any) => api.get('/vehicles/', { params }),
  get: (id: string) => api.get(`/vehicles/${id}/`),
  create: (data: any) => api.post('/vehicles/', data),
  update: (id: string, data: any) => api.put(`/vehicles/${id}/`, data),
  delete: (id: string) => api.delete(`/vehicles/${id}/`),
  getStats: () => api.get('/vehicles/stats/'),
};

export const driversAPI = {
  list: (params?: any) => api.get('/drivers/', { params }),
  get: (id: string) => api.get(`/drivers/${id}/`),
  create: (data: any) => api.post('/drivers/', data),
  update: (id: string, data: any) => api.put(`/drivers/${id}/`, data),
  delete: (id: string) => api.delete(`/drivers/${id}/`),
  getStats: () => api.get('/drivers/stats/'),
};

export const tripsAPI = {
  list: (params?: any) => api.get('/trips/', { params }),
  get: (id: string) => api.get(`/trips/${id}/`),
  create: (data: any) => api.post('/trips/', data),
  update: (id: string, data: any) => api.put(`/trips/${id}/`, data),
  delete: (id: string) => api.delete(`/trips/${id}/`),
  approve: (id: string) => api.post(`/trips/${id}/approve/`),
  start: (id: string, data: any) => api.post(`/trips/${id}/start/`, data),
  end: (id: string, data: any) => api.post(`/trips/${id}/end/`, data),
  getStats: () => api.get('/trips/stats/'),
};

export const fuelAPI = {
  listRequests: (params?: any) => api.get('/fuel/requests/', { params }),
  getRequest: (id: string) => api.get(`/fuel/requests/${id}/`),
  approveRequest: (id: string, data?: any) =>
    api.post(`/fuel/requests/${id}/approve/`, data || {}),
  rejectRequest: (id: string, data?: any) =>
    api.post(`/fuel/requests/${id}/reject/`, data || {}),
  listStations: () => api.get('/fuel/stations/'),
  getStats: () => api.get('/fuel/stats/'),
};

export const maintenanceAPI = {
  listRequests: (params?: any) => api.get('/maintenance/requests/', { params }),
  getRequest: (id: string) => api.get(`/maintenance/requests/${id}/`),
  approveRequest: (id: string, data?: any) =>
    api.post(`/maintenance/requests/${id}/approve/`, data || {}),
  listGarages: () => api.get('/maintenance/garages/'),
  listSpareParts: () => api.get('/maintenance/spare-parts/'),
  listReminders: () => api.get('/maintenance/reminders/'),
};

export const trackingAPI = {
  getGPSData: (params?: any) => api.get('/tracking/gps/', { params }),
  getLiveVehicles: () => api.get('/tracking/live/'),
  getVehicleTrack: (vehicleId: string, days?: number) =>
    api.get(`/tracking/vehicle/${vehicleId}/`, { params: { days } }),
  listGeofences: () => api.get('/tracking/geofences/'),
  getGeofenceAlerts: () => api.get('/tracking/geofence-alerts/'),
};

export const expensesAPI = {
  list: (params?: any) => api.get('/expenses/', { params }),
  get: (id: string) => api.get(`/expenses/${id}/`),
  create: (data: any) => api.post('/expenses/', data),
  update: (id: string, data: any) => api.put(`/expenses/${id}/`, data),
  delete: (id: string) => api.delete(`/expenses/${id}/`),
  listCategories: () => api.get('/expenses/categories/'),
  getStats: () => api.get('/expenses/stats/'),
};

export const notificationsAPI = {
  list: () => api.get('/notifications/'),
  get: (id: string) => api.get(`/notifications/${id}/`),
  markRead: (id: string) => api.post(`/notifications/${id}/read/`),
  markAllRead: () => api.post('/notifications/mark-all-read/'),
  getCount: () => api.get('/notifications/count/'),
};

export const aiAPI = {
  listInsights: (params?: any) => api.get('/ai/insights/', { params }),
  getInsight: (id: string) => api.get(`/ai/insights/${id}/`),
  markInsightRead: (id: string) => api.post(`/ai/insights/${id}/read/`),
  listReports: (params?: any) => api.get('/ai/reports/', { params }),
  chat: (query: string) => api.post('/ai/chat/', { query }),
};

export const companyAPI = {
  get: () => api.get('/companies/'),
  update: (id: string, data: any) => api.put(`/companies/${id}/`, data),
  getSettings: () => api.get('/companies/settings/'),
  updateSettings: (data: any) => api.put('/companies/settings/', data),
};

export const usersAPI = {
  list: (params?: any) => api.get('/accounts/users/', { params }),
  get: (id: string) => api.get(`/accounts/users/${id}/`),
  create: (data: any) => api.post('/accounts/register/', data),
  update: (id: string, data: any) => api.put(`/accounts/users/${id}/`, data),
  delete: (id: string) => api.delete(`/accounts/users/${id}/`),
};

export default api;
