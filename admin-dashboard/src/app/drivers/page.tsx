"use client";

import { useState, useEffect, useCallback } from "react";
import { Plus, Search, Edit, Trash2, Eye, Users, Star, Route, Loader2, AlertCircle, RefreshCw, ChevronLeft, ChevronRight } from "lucide-react";
import { driversAPI } from "@/lib/api";
import { Modal, FormField, FormInput, FormSelect, FormTextarea, ConfirmDialog } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface Driver {
  id: string;
  user: { id: string; username: string; email: string } | null;
  first_name: string;
  last_name: string;
  phone_number: string;
  company: string;
  date_of_birth: string;
  gender: string;
  address: string;
  emergency_contact_name: string;
  emergency_contact_phone: string;
  license_number: string;
  license_class: string;
  license_issue_date: string;
  license_expiry: string;
  employee_id: string;
  hire_date: string;
  employment_status: string;
  total_trips: number;
  total_distance_km: number;
  average_rating: number;
  safety_score: number;
  current_vehicle: { plate_number: string; id: string } | null;
  notes: string;
}

interface PaginatedResponse {
  count: number;
  results: Driver[];
  next: string | null;
  previous: string | null;
}

const emptyCreateForm = {
  username: "",
  email: "",
  password: "",
  first_name: "",
  last_name: "",
  phone_number: "",
  license_number: "",
  license_class: "",
  license_issue_date: "",
  license_expiry: "",
  date_of_birth: "",
  gender: "",
  address: "",
  emergency_contact_name: "",
  emergency_contact_phone: "",
  employee_id: "",
  hire_date: "",
  employment_status: "active",
  notes: "",
};

const emptyEditForm = {
  first_name: "",
  last_name: "",
  phone_number: "",
  license_number: "",
  license_class: "",
  license_issue_date: "",
  license_expiry: "",
  date_of_birth: "",
  gender: "",
  address: "",
  emergency_contact_name: "",
  emergency_contact_phone: "",
  employee_id: "",
  hire_date: "",
  employment_status: "active",
  notes: "",
};

const PAGE_SIZE = 20;

export default function DriversPage() {
  const { toast } = useToast();
  const [drivers, setDrivers] = useState<Driver[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [totalCount, setTotalCount] = useState(0);
  const [searchQuery, setSearchQuery] = useState("");
  const [statusFilter, setStatusFilter] = useState("all");
  const [page, setPage] = useState(1);
  const [searchDebounce, setSearchDebounce] = useState("");
  const [nextUrl, setNextUrl] = useState<string | null>(null);
  const [prevUrl, setPrevUrl] = useState<string | null>(null);

  const [addOpen, setAddOpen] = useState(false);
  const [editOpen, setEditOpen] = useState(false);
  const [viewOpen, setViewOpen] = useState(false);
  const [deleteOpen, setDeleteOpen] = useState(false);
  const [selectedDriver, setSelectedDriver] = useState<Driver | null>(null);
  const [createForm, setCreateForm] = useState(emptyCreateForm);
  const [editForm, setEditForm] = useState(emptyEditForm);
  const [submitting, setSubmitting] = useState(false);
  const [deleting, setDeleting] = useState(false);

  const totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));

  const fetchDrivers = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const params: Record<string, any> = { page, page_size: PAGE_SIZE };
      if (searchDebounce) params.search = searchDebounce;
      const res = await driversAPI.list(params);
      const data: PaginatedResponse = res.data;
      setDrivers(data.results);
      setTotalCount(data.count);
      setNextUrl(data.next);
      setPrevUrl(data.previous);
    } catch (err: any) {
      setError(err?.response?.data?.detail || err?.message || "Failed to load drivers");
    } finally {
      setLoading(false);
    }
  }, [page, searchDebounce]);

  useEffect(() => {
    fetchDrivers();
  }, [fetchDrivers]);

  useEffect(() => {
    const t = setTimeout(() => {
      setSearchDebounce(searchQuery);
      setPage(1);
    }, 400);
    return () => clearTimeout(t);
  }, [searchQuery]);

  const filteredDrivers = statusFilter === "all"
    ? drivers
    : drivers.filter((d) => d.employment_status === statusFilter);

  const statusCounts = {
    all: totalCount,
    active: drivers.filter((d) => d.employment_status === "active").length,
    on_trip: drivers.filter((d) => d.employment_status === "on_trip").length,
    on_leave: drivers.filter((d) => d.employment_status === "on_leave").length,
  };

  const openEdit = (driver: Driver) => {
    setSelectedDriver(driver);
    setEditForm({
      first_name: driver.first_name || "",
      last_name: driver.last_name || "",
      phone_number: driver.phone_number || "",
      license_number: driver.license_number || "",
      license_class: driver.license_class || "",
      license_issue_date: driver.license_issue_date || "",
      license_expiry: driver.license_expiry || "",
      date_of_birth: driver.date_of_birth || "",
      gender: driver.gender || "",
      address: driver.address || "",
      emergency_contact_name: driver.emergency_contact_name || "",
      emergency_contact_phone: driver.emergency_contact_phone || "",
      employee_id: driver.employee_id || "",
      hire_date: driver.hire_date || "",
      employment_status: driver.employment_status || "active",
      notes: driver.notes || "",
    });
    setEditOpen(true);
  };

  const openView = (driver: Driver) => {
    setSelectedDriver(driver);
    setViewOpen(true);
  };

  const openDelete = (driver: Driver) => {
    setSelectedDriver(driver);
    setDeleteOpen(true);
  };

  const handleCreate = async () => {
    try {
      setSubmitting(true);
      await driversAPI.create(createForm);
      toast("success", "Driver created successfully");
      setAddOpen(false);
      setCreateForm(emptyCreateForm);
      fetchDrivers();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || err.message || "Failed to create driver");
    } finally {
      setSubmitting(false);
    }
  };

  const handleUpdate = async () => {
    if (!selectedDriver) return;
    try {
      setSubmitting(true);
      await driversAPI.update(selectedDriver.id, editForm);
      toast("success", "Driver updated successfully");
      setEditOpen(false);
      setSelectedDriver(null);
      fetchDrivers();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || err.message || "Failed to update driver");
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async () => {
    if (!selectedDriver) return;
    try {
      setDeleting(true);
      await driversAPI.delete(selectedDriver.id);
      toast("success", "Driver deleted successfully");
      setDeleteOpen(false);
      setSelectedDriver(null);
      fetchDrivers();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || err.message || "Failed to delete driver");
    } finally {
      setDeleting(false);
    }
  };

  const detailRow = (label: string, value: string | number | null | undefined) => (
    <div className="flex justify-between py-2 border-b border-slate-50 last:border-0">
      <span className="text-sm text-slate-500">{label}</span>
      <span className="text-sm font-medium text-slate-800">{value || "—"}</span>
    </div>
  );

  const StatBox = ({ icon: Icon, label, value, color }: { icon: any; label: string; value: number; color: string }) => {
    const colors: Record<string, string> = {
      blue: "bg-blue-50 text-blue-600",
      green: "bg-emerald-50 text-emerald-600",
      orange: "bg-amber-50 text-amber-600",
      slate: "bg-slate-100 text-slate-500",
    };
    return (
      <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
        <div className="flex items-center gap-3">
          <div className={`p-2.5 rounded-xl ${colors[color]}`}>
            <Icon className="w-5 h-5" />
          </div>
          <div>
            <p className="text-xs text-slate-500 font-medium">{label}</p>
            <p className="text-xl font-bold text-slate-900">{value}</p>
          </div>
        </div>
      </div>
    );
  };

  const CreateForm = () => (
    <div className="space-y-4">
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Username" required>
          <FormInput
            placeholder="Username"
            value={createForm.username}
            onChange={(e) => setCreateForm({ ...createForm, username: e.target.value })}
          />
        </FormField>
        <FormField label="Email" required>
          <FormInput
            type="email"
            placeholder="email@example.com"
            value={createForm.email}
            onChange={(e) => setCreateForm({ ...createForm, email: e.target.value })}
          />
        </FormField>
      </div>
      <FormField label="Password" required>
        <FormInput
          type="password"
          placeholder="Password"
          value={createForm.password}
          onChange={(e) => setCreateForm({ ...createForm, password: e.target.value })}
        />
      </FormField>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="First Name" required>
          <FormInput
            placeholder="First name"
            value={createForm.first_name}
            onChange={(e) => setCreateForm({ ...createForm, first_name: e.target.value })}
          />
        </FormField>
        <FormField label="Last Name" required>
          <FormInput
            placeholder="Last name"
            value={createForm.last_name}
            onChange={(e) => setCreateForm({ ...createForm, last_name: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Phone Number">
          <FormInput
            placeholder="Phone number"
            value={createForm.phone_number}
            onChange={(e) => setCreateForm({ ...createForm, phone_number: e.target.value })}
          />
        </FormField>
        <FormField label="Employee ID">
          <FormInput
            placeholder="Employee ID"
            value={createForm.employee_id}
            onChange={(e) => setCreateForm({ ...createForm, employee_id: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="License Number" required>
          <FormInput
            placeholder="License number"
            value={createForm.license_number}
            onChange={(e) => setCreateForm({ ...createForm, license_number: e.target.value })}
          />
        </FormField>
        <FormField label="License Class">
          <FormInput
            placeholder="e.g. A, B, C"
            value={createForm.license_class}
            onChange={(e) => setCreateForm({ ...createForm, license_class: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="License Issue Date">
          <FormInput
            type="date"
            value={createForm.license_issue_date}
            onChange={(e) => setCreateForm({ ...createForm, license_issue_date: e.target.value })}
          />
        </FormField>
        <FormField label="License Expiry">
          <FormInput
            type="date"
            value={createForm.license_expiry}
            onChange={(e) => setCreateForm({ ...createForm, license_expiry: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Date of Birth">
          <FormInput
            type="date"
            value={createForm.date_of_birth}
            onChange={(e) => setCreateForm({ ...createForm, date_of_birth: e.target.value })}
          />
        </FormField>
        <FormField label="Gender">
          <FormSelect
            value={createForm.gender}
            onChange={(e) => setCreateForm({ ...createForm, gender: e.target.value })}
          >
            <option value="">Select gender</option>
            <option value="male">Male</option>
            <option value="female">Female</option>
            <option value="other">Other</option>
          </FormSelect>
        </FormField>
      </div>
      <FormField label="Address">
        <FormTextarea
          rows={2}
          placeholder="Address"
          value={createForm.address}
          onChange={(e) => setCreateForm({ ...createForm, address: e.target.value })}
        />
      </FormField>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Emergency Contact Name">
          <FormInput
            placeholder="Emergency contact"
            value={createForm.emergency_contact_name}
            onChange={(e) => setCreateForm({ ...createForm, emergency_contact_name: e.target.value })}
          />
        </FormField>
        <FormField label="Emergency Contact Phone">
          <FormInput
            placeholder="Emergency phone"
            value={createForm.emergency_contact_phone}
            onChange={(e) => setCreateForm({ ...createForm, emergency_contact_phone: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Hire Date">
          <FormInput
            type="date"
            value={createForm.hire_date}
            onChange={(e) => setCreateForm({ ...createForm, hire_date: e.target.value })}
          />
        </FormField>
        <FormField label="Employment Status">
          <FormSelect
            value={createForm.employment_status}
            onChange={(e) => setCreateForm({ ...createForm, employment_status: e.target.value })}
          >
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
            <option value="on_trip">On Trip</option>
            <option value="on_leave">On Leave</option>
          </FormSelect>
        </FormField>
      </div>
      <FormField label="Notes">
        <FormTextarea
          rows={3}
          placeholder="Additional notes..."
          value={createForm.notes}
          onChange={(e) => setCreateForm({ ...createForm, notes: e.target.value })}
        />
      </FormField>
      <div className="flex justify-end gap-3 pt-2">
        <button
          onClick={() => setAddOpen(false)}
          className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors"
        >
          Cancel
        </button>
        <button
          onClick={handleCreate}
          disabled={submitting || !createForm.username || !createForm.email || !createForm.password || !createForm.first_name || !createForm.last_name}
          className="px-5 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50 flex items-center gap-2"
        >
          {submitting && <Loader2 className="w-4 h-4 animate-spin" />}
          Create Driver
        </button>
      </div>
    </div>
  );

  const EditForm = () => (
    <div className="space-y-4">
      <div className="grid grid-cols-2 gap-4">
        <FormField label="First Name" required>
          <FormInput
            placeholder="First name"
            value={editForm.first_name}
            onChange={(e) => setEditForm({ ...editForm, first_name: e.target.value })}
          />
        </FormField>
        <FormField label="Last Name" required>
          <FormInput
            placeholder="Last name"
            value={editForm.last_name}
            onChange={(e) => setEditForm({ ...editForm, last_name: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Phone Number">
          <FormInput
            placeholder="Phone number"
            value={editForm.phone_number}
            onChange={(e) => setEditForm({ ...editForm, phone_number: e.target.value })}
          />
        </FormField>
        <FormField label="Employee ID">
          <FormInput
            placeholder="Employee ID"
            value={editForm.employee_id}
            onChange={(e) => setEditForm({ ...editForm, employee_id: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="License Number" required>
          <FormInput
            placeholder="License number"
            value={editForm.license_number}
            onChange={(e) => setEditForm({ ...editForm, license_number: e.target.value })}
          />
        </FormField>
        <FormField label="License Class">
          <FormInput
            placeholder="e.g. A, B, C"
            value={editForm.license_class}
            onChange={(e) => setEditForm({ ...editForm, license_class: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="License Issue Date">
          <FormInput
            type="date"
            value={editForm.license_issue_date}
            onChange={(e) => setEditForm({ ...editForm, license_issue_date: e.target.value })}
          />
        </FormField>
        <FormField label="License Expiry">
          <FormInput
            type="date"
            value={editForm.license_expiry}
            onChange={(e) => setEditForm({ ...editForm, license_expiry: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Date of Birth">
          <FormInput
            type="date"
            value={editForm.date_of_birth}
            onChange={(e) => setEditForm({ ...editForm, date_of_birth: e.target.value })}
          />
        </FormField>
        <FormField label="Gender">
          <FormSelect
            value={editForm.gender}
            onChange={(e) => setEditForm({ ...editForm, gender: e.target.value })}
          >
            <option value="">Select gender</option>
            <option value="male">Male</option>
            <option value="female">Female</option>
            <option value="other">Other</option>
          </FormSelect>
        </FormField>
      </div>
      <FormField label="Address">
        <FormTextarea
          rows={2}
          placeholder="Address"
          value={editForm.address}
          onChange={(e) => setEditForm({ ...editForm, address: e.target.value })}
        />
      </FormField>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Emergency Contact Name">
          <FormInput
            placeholder="Emergency contact"
            value={editForm.emergency_contact_name}
            onChange={(e) => setEditForm({ ...editForm, emergency_contact_name: e.target.value })}
          />
        </FormField>
        <FormField label="Emergency Contact Phone">
          <FormInput
            placeholder="Emergency phone"
            value={editForm.emergency_contact_phone}
            onChange={(e) => setEditForm({ ...editForm, emergency_contact_phone: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Hire Date">
          <FormInput
            type="date"
            value={editForm.hire_date}
            onChange={(e) => setEditForm({ ...editForm, hire_date: e.target.value })}
          />
        </FormField>
        <FormField label="Employment Status">
          <FormSelect
            value={editForm.employment_status}
            onChange={(e) => setEditForm({ ...editForm, employment_status: e.target.value })}
          >
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
            <option value="on_trip">On Trip</option>
            <option value="on_leave">On Leave</option>
          </FormSelect>
        </FormField>
      </div>
      <FormField label="Notes">
        <FormTextarea
          rows={3}
          placeholder="Additional notes..."
          value={editForm.notes}
          onChange={(e) => setEditForm({ ...editForm, notes: e.target.value })}
        />
      </FormField>
      <div className="flex justify-end gap-3 pt-2">
        <button
          onClick={() => setEditOpen(false)}
          className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors"
        >
          Cancel
        </button>
        <button
          onClick={handleUpdate}
          disabled={submitting || !editForm.first_name || !editForm.last_name}
          className="px-5 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50 flex items-center gap-2"
        >
          {submitting && <Loader2 className="w-4 h-4 animate-spin" />}
          Update Driver
        </button>
      </div>
    </div>
  );

  const getDriverName = (driver: Driver) => {
    const first = driver.first_name || "";
    const last = driver.last_name || "";
    if (first || last) return `${first} ${last}`.trim();
    return driver.user?.username || "Unknown";
  };

  const getInitials = (driver: Driver) => {
    const first = driver.first_name || driver.user?.username || "";
    const last = driver.last_name || "";
    return `${first[0] || ""}${last[0] || ""}`.toUpperCase() || "?";
  };

  const getPhone = (driver: Driver) => driver.phone_number || "";

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Drivers</h1>
          <p className="text-sm text-slate-500 mt-1">{totalCount} drivers in your team</p>
        </div>
        <button
          onClick={() => { setCreateForm(emptyCreateForm); setAddOpen(true); }}
          className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white rounded-xl hover:bg-blue-700 text-sm font-semibold shadow-sm transition-colors"
        >
          <Plus className="w-4 h-4" />
          Add Driver
        </button>
      </div>

      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <StatBox icon={Users} label="Total" value={statusCounts.all} color="blue" />
        <StatBox icon={Users} label="Active" value={statusCounts.active} color="green" />
        <StatBox icon={Route} label="On Trip" value={statusCounts.on_trip} color="orange" />
        <StatBox icon={Users} label="On Leave" value={statusCounts.on_leave} color="slate" />
      </div>

      {/* Error */}
      {error && (
        <div className="bg-red-50 border border-red-200 rounded-2xl p-4 flex items-center gap-3">
          <AlertCircle className="w-5 h-5 text-red-500 flex-shrink-0" />
          <p className="text-sm text-red-700 flex-1">{error}</p>
          <button
            onClick={fetchDrivers}
            className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-100 rounded-lg transition-colors"
          >
            <RefreshCw className="w-3.5 h-3.5" />
            Retry
          </button>
        </div>
      )}

      {/* Status Tabs + Search */}
      <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm space-y-4">
        <div className="flex gap-2">
          {(["all", "active", "on_trip", "on_leave"] as const).map((status) => (
            <button
              key={status}
              onClick={() => { setStatusFilter(status); setPage(1); }}
              className={`px-4 py-2 rounded-xl text-sm font-medium transition-all ${
                statusFilter === status
                  ? "bg-blue-600 text-white shadow-sm"
                  : "bg-slate-50 text-slate-600 border border-slate-200 hover:bg-slate-100"
              }`}
            >
              {status.replace("_", " ").replace(/\b\w/g, (l) => l.toUpperCase())}
              <span className={`ml-1.5 text-xs ${statusFilter === status ? "text-blue-200" : "text-slate-400"}`}>
                ({statusCounts[status]})
              </span>
            </button>
          ))}
        </div>
        <div className="relative">
          <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-[18px] h-[18px] text-slate-400" />
          <input
            type="text"
            placeholder="Search by name, license or phone..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="w-full pl-11 pr-4 py-2.5 bg-slate-50 border border-slate-100 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
          />
        </div>
      </div>

      {/* Table */}
      <div className="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
        <table className="w-full">
          <thead className="bg-slate-50/80">
            <tr>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Driver</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">License</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Status</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Rating</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Trips</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Vehicle</th>
              <th className="px-6 py-3.5 text-right text-xs font-semibold text-slate-500 uppercase tracking-wider">Actions</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {loading && (
              <tr>
                <td colSpan={7} className="px-6 py-12 text-center">
                  <Loader2 className="w-6 h-6 text-blue-600 animate-spin mx-auto" />
                </td>
              </tr>
            )}
            {!loading && filteredDrivers.map((driver) => {
              const initials = getInitials(driver);
              const vehiclePlate = driver.current_vehicle?.plate_number || "Unassigned";

              return (
                <tr key={driver.id} className="hover:bg-slate-50/50 transition-colors">
                  <td className="px-6 py-4">
                    <div className="flex items-center gap-3">
                      <div className="w-10 h-10 bg-gradient-to-br from-blue-500 to-blue-600 rounded-xl flex items-center justify-center shadow-sm">
                        <span className="text-white text-sm font-semibold">{initials}</span>
                      </div>
                      <div>
                        <p className="font-semibold text-slate-800">{getDriverName(driver)}</p>
                        <p className="text-xs text-slate-400">{getPhone(driver)}</p>
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4">
                    <span className="text-sm text-slate-600 font-mono">{driver.license_number}</span>
                  </td>
                  <td className="px-6 py-4">
                    <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${
                      driver.employment_status === "active"
                        ? "bg-emerald-50 text-emerald-700"
                        : driver.employment_status === "on_trip"
                        ? "bg-blue-50 text-blue-700"
                        : driver.employment_status === "on_leave"
                        ? "bg-amber-50 text-amber-700"
                        : "bg-slate-100 text-slate-600"
                    }`}>
                      {driver.employment_status.replace("_", " ").replace(/\b\w/g, (l) => l.toUpperCase())}
                    </span>
                  </td>
                  <td className="px-6 py-4">
                    <div className="flex items-center gap-1.5">
                      <Star className="w-4 h-4 text-amber-400 fill-amber-400" />
                      <span className="text-sm font-semibold text-slate-700">{driver.average_rating ?? "N/A"}</span>
                    </div>
                  </td>
                  <td className="px-6 py-4">
                    <span className="text-sm text-slate-600">{driver.total_trips ?? 0}</span>
                  </td>
                  <td className="px-6 py-4">
                    <span className={`text-sm font-mono ${vehiclePlate === "Unassigned" ? "text-slate-400 italic" : "text-slate-700"}`}>
                      {vehiclePlate}
                    </span>
                  </td>
                  <td className="px-6 py-4 text-right">
                    <div className="flex items-center justify-end gap-1">
                      <button onClick={() => openView(driver)} className="p-2 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors">
                        <Eye className="w-4 h-4" />
                      </button>
                      <button onClick={() => openEdit(driver)} className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors">
                        <Edit className="w-4 h-4" />
                      </button>
                      <button onClick={() => openDelete(driver)} className="p-2 text-slate-400 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors">
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
        {!loading && filteredDrivers.length === 0 && (
          <div className="text-center py-12">
            <Users className="w-12 h-12 text-slate-300 mx-auto mb-3" />
            <p className="text-sm text-slate-500">No drivers found matching your criteria.</p>
          </div>
        )}
      </div>

      {/* Pagination */}
      {totalPages > 1 && (
        <div className="flex items-center justify-between">
          <p className="text-sm text-slate-500">
            Page {page} of {totalPages}
          </p>
          <div className="flex gap-2">
            <button
              onClick={() => setPage((p) => Math.max(1, p - 1))}
              disabled={page === 1}
              className="flex items-center gap-1.5 px-4 py-2 text-sm font-medium text-slate-600 bg-white border border-slate-200 rounded-xl hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
            >
              <ChevronLeft className="w-4 h-4" />
              Previous
            </button>
            <button
              onClick={() => setPage((p) => Math.min(totalPages, p + 1))}
              disabled={page === totalPages}
              className="flex items-center gap-1.5 px-4 py-2 text-sm font-medium text-slate-600 bg-white border border-slate-200 rounded-xl hover:bg-slate-50 disabled:opacity-40 disabled:cursor-not-allowed transition-colors"
            >
              Next
              <ChevronRight className="w-4 h-4" />
            </button>
          </div>
        </div>
      )}

      {/* Add Modal */}
      <Modal isOpen={addOpen} onClose={() => setAddOpen(false)} title="Add Driver" size="lg">
        <CreateForm />
      </Modal>

      {/* Edit Modal */}
      <Modal isOpen={editOpen} onClose={() => setEditOpen(false)} title="Edit Driver" size="lg">
        <EditForm />
      </Modal>

      {/* View Modal */}
      <Modal isOpen={viewOpen} onClose={() => setViewOpen(false)} title="Driver Details" size="lg">
        {selectedDriver && (
          <div className="space-y-1">
            {detailRow("Username", selectedDriver.user?.username)}
            {detailRow("Email", selectedDriver.user?.email)}
            {detailRow("Employee ID", selectedDriver.employee_id)}
            {detailRow("Date of Birth", selectedDriver.date_of_birth)}
            {detailRow("Gender", selectedDriver.gender)}
            {detailRow("Address", selectedDriver.address)}
            {detailRow("License Number", selectedDriver.license_number)}
            {detailRow("License Class", selectedDriver.license_class)}
            {detailRow("License Issue Date", selectedDriver.license_issue_date)}
            {detailRow("License Expiry", selectedDriver.license_expiry)}
            {detailRow("Hire Date", selectedDriver.hire_date)}
            {detailRow("Employment Status", selectedDriver.employment_status)}
            {detailRow("Total Trips", selectedDriver.total_trips)}
            {detailRow("Total Distance (km)", selectedDriver.total_distance_km)}
            {detailRow("Average Rating", selectedDriver.average_rating)}
            {detailRow("Safety Score", selectedDriver.safety_score)}
            {detailRow("Current Vehicle", selectedDriver.current_vehicle?.plate_number || "Unassigned")}
            {detailRow("Emergency Contact", selectedDriver.emergency_contact_name)}
            {detailRow("Emergency Phone", selectedDriver.emergency_contact_phone)}
            {detailRow("Notes", selectedDriver.notes)}
          </div>
        )}
      </Modal>

      {/* Delete Confirm */}
      <ConfirmDialog
        isOpen={deleteOpen}
        onClose={() => setDeleteOpen(false)}
        onConfirm={handleDelete}
        title="Delete Driver"
        message={`Are you sure you want to delete driver ${getDriverName(selectedDriver || {} as Driver)}? This action cannot be undone.`}
        confirmText="Delete"
        loading={deleting}
      />
    </div>
  );
}
