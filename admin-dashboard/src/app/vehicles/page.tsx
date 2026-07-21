"use client";

import { useState, useEffect, useCallback } from "react";
import { Plus, Search, Edit, Trash2, Eye, Car, Loader2, ChevronLeft, ChevronRight } from "lucide-react";
import { vehiclesAPI } from "@/lib/api";
import { Modal, FormField, FormInput, FormSelect, FormTextarea, ConfirmDialog } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface Vehicle {
  id: string;
  plate_number: string;
  vin: string;
  engine_number: string;
  make: string;
  model: string;
  year: number;
  color: string;
  category: string;
  fuel_type: string;
  status: string;
  capacity: string;
  payload_capacity_kg: string;
  odometer: string | number;
  insurance_provider: string;
  insurance_policy_number: string;
  insurance_expiry: string;
  ownership_type: string;
  purchase_date: string;
  purchase_price: string;
  registration_expiry: string;
  assigned_driver: { first_name: string; last_name: string } | null;
  notes: string;
}

interface PaginatedResponse {
  count: number;
  results: Vehicle[];
  next: string | null;
  previous: string | null;
}

const emptyForm = {
  plate_number: "",
  make: "",
  model: "",
  year: new Date().getFullYear(),
  color: "",
  fuel_type: "diesel",
  status: "active",
  category: "",
  capacity: "",
  odometer: "",
  notes: "",
};

const PAGE_SIZE = 20;

export default function VehiclesPage() {
  const { toast } = useToast();
  const [vehicles, setVehicles] = useState<Vehicle[]>([]);
  const [totalCount, setTotalCount] = useState(0);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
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
  const [selectedVehicle, setSelectedVehicle] = useState<Vehicle | null>(null);
  const [form, setForm] = useState(emptyForm);
  const [submitting, setSubmitting] = useState(false);
  const [deleting, setDeleting] = useState(false);

  const totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));

  const fetchVehicles = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const params: Record<string, any> = { page, page_size: PAGE_SIZE };
      if (searchDebounce) params.search = searchDebounce;
      const res = await vehiclesAPI.list(params);
      const data: PaginatedResponse = res.data;
      setVehicles(data.results);
      setTotalCount(data.count);
      setNextUrl(data.next);
      setPrevUrl(data.previous);
    } catch (err: any) {
      setError(err?.response?.data?.detail || err.message || "Failed to load vehicles");
    } finally {
      setLoading(false);
    }
  }, [page, searchDebounce]);

  useEffect(() => {
    fetchVehicles();
  }, [fetchVehicles]);

  useEffect(() => {
    const t = setTimeout(() => {
      setSearchDebounce(searchQuery);
      setPage(1);
    }, 400);
    return () => clearTimeout(t);
  }, [searchQuery]);

  const filteredVehicles = statusFilter === "all"
    ? vehicles
    : vehicles.filter((v) => v.status === statusFilter);

  const statusCounts = {
    all: totalCount,
    active: vehicles.filter((v) => v.status === "active").length,
    maintenance: vehicles.filter((v) => v.status === "maintenance").length,
    inactive: vehicles.filter((v) => v.status === "inactive").length,
  };

  const getDriverName = (driver: Vehicle["assigned_driver"]) => {
    if (!driver) return null;
    return `${driver.first_name} ${driver.last_name}`;
  };

  const formatOdometer = (val: string | number) => {
    const num = typeof val === "string" ? parseInt(val.replace(/[^0-9]/g, ""), 10) : val;
    return isNaN(num) ? String(val) : `${num.toLocaleString()} km`;
  };

  const openEdit = (vehicle: Vehicle) => {
    setSelectedVehicle(vehicle);
    setForm({
      plate_number: vehicle.plate_number || "",
      make: vehicle.make || "",
      model: vehicle.model || "",
      year: vehicle.year || new Date().getFullYear(),
      color: vehicle.color || "",
      fuel_type: vehicle.fuel_type || "diesel",
      status: vehicle.status || "active",
      category: vehicle.category || "",
      capacity: vehicle.capacity || "",
      odometer: vehicle.odometer != null ? String(vehicle.odometer) : "",
      notes: vehicle.notes || "",
    });
    setEditOpen(true);
  };

  const openView = (vehicle: Vehicle) => {
    setSelectedVehicle(vehicle);
    setViewOpen(true);
  };

  const openDelete = (vehicle: Vehicle) => {
    setSelectedVehicle(vehicle);
    setDeleteOpen(true);
  };

  const handleCreate = async () => {
    try {
      setSubmitting(true);
      await vehiclesAPI.create(form);
      toast("success", "Vehicle created successfully");
      setAddOpen(false);
      setForm(emptyForm);
      fetchVehicles();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || err.message || "Failed to create vehicle");
    } finally {
      setSubmitting(false);
    }
  };

  const handleUpdate = async () => {
    if (!selectedVehicle) return;
    try {
      setSubmitting(true);
      await vehiclesAPI.update(selectedVehicle.id, form);
      toast("success", "Vehicle updated successfully");
      setEditOpen(false);
      setSelectedVehicle(null);
      fetchVehicles();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || err.message || "Failed to update vehicle");
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async () => {
    if (!selectedVehicle) return;
    try {
      setDeleting(true);
      await vehiclesAPI.delete(selectedVehicle.id);
      toast("success", "Vehicle deleted successfully");
      setDeleteOpen(false);
      setSelectedVehicle(null);
      fetchVehicles();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || err.message || "Failed to delete vehicle");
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

  if (loading && vehicles.length === 0) {
    return (
      <div className="flex items-center justify-center min-h-[400px]">
        <Loader2 className="w-8 h-8 text-blue-600 animate-spin" />
      </div>
    );
  }

  if (error && vehicles.length === 0) {
    return (
      <div className="flex flex-col items-center justify-center min-h-[400px] gap-4">
        <p className="text-red-600 text-sm">{error}</p>
        <button
          onClick={fetchVehicles}
          className="px-4 py-2 bg-blue-600 text-white rounded-xl text-sm font-semibold hover:bg-blue-700 transition-colors"
        >
          Retry
        </button>
      </div>
    );
  }

  const VehicleForm = ({ isEdit }: { isEdit: boolean }) => (
    <div className="space-y-4">
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Plate Number" required>
          <FormInput
            placeholder="e.g. ABC-1234"
            value={form.plate_number}
            onChange={(e) => setForm({ ...form, plate_number: e.target.value })}
          />
        </FormField>
        <FormField label="Year" required>
          <FormInput
            type="number"
            value={form.year}
            onChange={(e) => setForm({ ...form, year: parseInt(e.target.value) || 0 })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Make" required>
          <FormInput
            placeholder="e.g. Toyota"
            value={form.make}
            onChange={(e) => setForm({ ...form, make: e.target.value })}
          />
        </FormField>
        <FormField label="Model" required>
          <FormInput
            placeholder="e.g. Hilux"
            value={form.model}
            onChange={(e) => setForm({ ...form, model: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Color">
          <FormInput
            placeholder="e.g. White"
            value={form.color}
            onChange={(e) => setForm({ ...form, color: e.target.value })}
          />
        </FormField>
        <FormField label="Category">
          <FormInput
            placeholder="e.g. Pickup"
            value={form.category}
            onChange={(e) => setForm({ ...form, category: e.target.value })}
          />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Fuel Type" required>
          <FormSelect
            value={form.fuel_type}
            onChange={(e) => setForm({ ...form, fuel_type: e.target.value })}
          >
            <option value="diesel">Diesel</option>
            <option value="gasoline">Gasoline</option>
            <option value="electric">Electric</option>
            <option value="hybrid">Hybrid</option>
          </FormSelect>
        </FormField>
        <FormField label="Status" required>
          <FormSelect
            value={form.status}
            onChange={(e) => setForm({ ...form, status: e.target.value })}
          >
            <option value="active">Active</option>
            <option value="inactive">Inactive</option>
            <option value="maintenance">Maintenance</option>
            <option value="retired">Retired</option>
          </FormSelect>
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Capacity">
          <FormInput
            placeholder="e.g. 5 passengers"
            value={form.capacity}
            onChange={(e) => setForm({ ...form, capacity: e.target.value })}
          />
        </FormField>
        <FormField label="Odometer (km)">
          <FormInput
            type="number"
            placeholder="e.g. 50000"
            value={form.odometer}
            onChange={(e) => setForm({ ...form, odometer: e.target.value })}
          />
        </FormField>
      </div>
      <FormField label="Notes">
        <FormTextarea
          rows={3}
          placeholder="Additional notes..."
          value={form.notes}
          onChange={(e) => setForm({ ...form, notes: e.target.value })}
        />
      </FormField>
      <div className="flex justify-end gap-3 pt-2">
        <button
          onClick={() => { setAddOpen(false); setEditOpen(false); }}
          className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors"
        >
          Cancel
        </button>
        <button
          onClick={isEdit ? handleUpdate : handleCreate}
          disabled={submitting || !form.plate_number || !form.make || !form.model}
          className="px-5 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50 flex items-center gap-2"
        >
          {submitting && <Loader2 className="w-4 h-4 animate-spin" />}
          {isEdit ? "Update Vehicle" : "Create Vehicle"}
        </button>
      </div>
    </div>
  );

  return (
    <div className="space-y-6 animate-fade-in">
      {/* Header */}
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Vehicles</h1>
          <p className="text-sm text-slate-500 mt-1">{totalCount} vehicles in your fleet</p>
        </div>
        <button
          onClick={() => { setForm(emptyForm); setAddOpen(true); }}
          className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white rounded-xl hover:bg-blue-700 text-sm font-semibold shadow-sm transition-colors"
        >
          <Plus className="w-4 h-4" />
          Add Vehicle
        </button>
      </div>

      {/* Status Tabs */}
      <div className="flex gap-2">
        {(["all", "active", "maintenance", "inactive"] as const).map((status) => (
          <button
            key={status}
            onClick={() => { setStatusFilter(status); setPage(1); }}
            className={`px-4 py-2 rounded-xl text-sm font-medium transition-all ${
              statusFilter === status
                ? "bg-blue-600 text-white shadow-sm"
                : "bg-white text-slate-600 border border-slate-200 hover:bg-slate-50"
            }`}
          >
            {status.charAt(0).toUpperCase() + status.slice(1)}
            <span
              className={`ml-2 text-xs px-1.5 py-0.5 rounded-md ${
                statusFilter === status ? "bg-white/20" : "bg-slate-100"
              }`}
            >
              {statusCounts[status]}
            </span>
          </button>
        ))}
      </div>

      {/* Search */}
      <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
        <div className="relative">
          <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-[18px] h-[18px] text-slate-400" />
          <input
            type="text"
            placeholder="Search by plate, make, or model..."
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
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Vehicle</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Make / Model</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Year</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Status</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Driver</th>
              <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Odometer</th>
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
            {!loading && filteredVehicles.map((vehicle) => {
              const driverName = getDriverName(vehicle.assigned_driver);
              return (
                <tr key={vehicle.id} className="hover:bg-slate-50/50 transition-colors">
                  <td className="px-6 py-4">
                    <div className="flex items-center gap-3">
                      <div className="w-10 h-10 bg-blue-50 rounded-xl flex items-center justify-center">
                        <Car className="w-5 h-5 text-blue-600" />
                      </div>
                      <div>
                        <p className="font-semibold text-slate-800 font-mono">{vehicle.plate_number}</p>
                        <p className="text-xs text-slate-400">{vehicle.fuel_type}</p>
                      </div>
                    </div>
                  </td>
                  <td className="px-6 py-4">
                    <span className="text-sm text-slate-700">{vehicle.make} {vehicle.model}</span>
                  </td>
                  <td className="px-6 py-4">
                    <span className="text-sm text-slate-600">{vehicle.year}</span>
                  </td>
                  <td className="px-6 py-4">
                    <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${
                      vehicle.status === "active"
                        ? "bg-emerald-50 text-emerald-700"
                        : vehicle.status === "maintenance"
                        ? "bg-amber-50 text-amber-700"
                        : "bg-slate-100 text-slate-600"
                    }`}>
                      {vehicle.status.charAt(0).toUpperCase() + vehicle.status.slice(1)}
                    </span>
                  </td>
                  <td className="px-6 py-4">
                    <span className={`text-sm ${!driverName ? "text-slate-400 italic" : "text-slate-700"}`}>
                      {driverName || "Unassigned"}
                    </span>
                  </td>
                  <td className="px-6 py-4">
                    <span className="text-sm text-slate-600 font-mono">{formatOdometer(vehicle.odometer)}</span>
                  </td>
                  <td className="px-6 py-4 text-right">
                    <div className="flex items-center justify-end gap-1">
                      <button onClick={() => openView(vehicle)} className="p-2 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors">
                        <Eye className="w-4 h-4" />
                      </button>
                      <button onClick={() => openEdit(vehicle)} className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors">
                        <Edit className="w-4 h-4" />
                      </button>
                      <button onClick={() => openDelete(vehicle)} className="p-2 text-slate-400 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors">
                        <Trash2 className="w-4 h-4" />
                      </button>
                    </div>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
        {!loading && filteredVehicles.length === 0 && (
          <div className="text-center py-12">
            <Car className="w-12 h-12 text-slate-300 mx-auto mb-3" />
            <p className="text-sm text-slate-500">No vehicles found matching your criteria.</p>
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
      <Modal isOpen={addOpen} onClose={() => setAddOpen(false)} title="Add Vehicle" size="lg">
        <VehicleForm isEdit={false} />
      </Modal>

      {/* Edit Modal */}
      <Modal isOpen={editOpen} onClose={() => setEditOpen(false)} title="Edit Vehicle" size="lg">
        <VehicleForm isEdit={true} />
      </Modal>

      {/* View Modal */}
      <Modal isOpen={viewOpen} onClose={() => setViewOpen(false)} title="Vehicle Details" size="lg">
        {selectedVehicle && (
          <div className="space-y-1">
            {detailRow("Plate Number", selectedVehicle.plate_number)}
            {detailRow("VIN", selectedVehicle.vin)}
            {detailRow("Engine Number", selectedVehicle.engine_number)}
            {detailRow("Make", selectedVehicle.make)}
            {detailRow("Model", selectedVehicle.model)}
            {detailRow("Year", selectedVehicle.year)}
            {detailRow("Color", selectedVehicle.color)}
            {detailRow("Category", selectedVehicle.category)}
            {detailRow("Fuel Type", selectedVehicle.fuel_type)}
            {detailRow("Status", selectedVehicle.status)}
            {detailRow("Capacity", selectedVehicle.capacity)}
            {detailRow("Payload (kg)", selectedVehicle.payload_capacity_kg)}
            {detailRow("Odometer", formatOdometer(selectedVehicle.odometer))}
            {detailRow("Insurance Provider", selectedVehicle.insurance_provider)}
            {detailRow("Policy Number", selectedVehicle.insurance_policy_number)}
            {detailRow("Insurance Expiry", selectedVehicle.insurance_expiry)}
            {detailRow("Ownership Type", selectedVehicle.ownership_type)}
            {detailRow("Purchase Date", selectedVehicle.purchase_date)}
            {detailRow("Purchase Price", selectedVehicle.purchase_price)}
            {detailRow("Registration Expiry", selectedVehicle.registration_expiry)}
            {detailRow("Assigned Driver", getDriverName(selectedVehicle.assigned_driver) || "Unassigned")}
            {detailRow("Notes", selectedVehicle.notes)}
          </div>
        )}
      </Modal>

      {/* Delete Confirm */}
      <ConfirmDialog
        isOpen={deleteOpen}
        onClose={() => setDeleteOpen(false)}
        onConfirm={handleDelete}
        title="Delete Vehicle"
        message={`Are you sure you want to delete vehicle ${selectedVehicle?.plate_number || ""}? This action cannot be undone.`}
        confirmText="Delete"
        loading={deleting}
      />
    </div>
  );
}
