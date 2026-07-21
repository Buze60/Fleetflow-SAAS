"use client";

import { useEffect, useState, useCallback } from "react";
import {
  Plus,
  Search,
  MapPin,
  Clock,
  ArrowUpRight,
  CheckCircle,
  XCircle,
  AlertTriangle,
  Loader2,
  Play,
  StopCircle,
  Eye,
  Pencil,
  Trash2,
  CircleCheck,
  X,
} from "lucide-react";
import { tripsAPI, vehiclesAPI, driversAPI } from "@/lib/api";
import { Modal, FormField, FormInput, FormSelect, FormTextarea, ConfirmDialog } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface Trip {
  id: string;
  trip_number: string;
  title: string;
  purpose: string;
  vehicle?: { id: string; plate_number: string; name?: string };
  driver?: { id: string; first_name: string; last_name: string };
  origin: string;
  destination: string;
  scheduled_start?: string;
  scheduled_end?: string;
  estimated_distance_km?: string;
  estimated_fuel_liters?: string;
  status: string;
  estimated_cost?: string;
  actual_cost?: string;
  passenger_count?: number;
  cargo_description?: string;
  notes?: string;
}

interface Vehicle { id: string; plate_number: string; name?: string }
interface Driver { id: string; first_name: string; last_name: string; full_name?: string }

const emptyForm = {
  title: "",
  purpose: "",
  vehicle: "",
  driver: "",
  origin: "",
  destination: "",
  scheduled_start: "",
  scheduled_end: "",
  estimated_distance_km: "",
  estimated_fuel_liters: "",
  estimated_cost: "",
  passenger_count: "",
  cargo_description: "",
  notes: "",
};

export default function TripsPage() {
  const { toast } = useToast();
  const [trips, setTrips] = useState<Trip[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [statusFilter, setStatusFilter] = useState("all");
  const [search, setSearch] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");

  // Modals
  const [showCreate, setShowCreate] = useState(false);
  const [showEdit, setShowEdit] = useState(false);
  const [showView, setShowView] = useState(false);
  const [viewTrip, setViewTrip] = useState<Trip | null>(null);
  const [editTrip, setEditTrip] = useState<Trip | null>(null);

  // Form
  const [form, setForm] = useState(emptyForm);
  const [submitting, setSubmitting] = useState(false);
  const [actionLoading, setActionLoading] = useState<string | null>(null);

  // Select options
  const [vehicles, setVehicles] = useState<Vehicle[]>([]);
  const [driversList, setDriversList] = useState<Driver[]>([]);

  // Search debounce
  useEffect(() => {
    const t = setTimeout(() => setDebouncedSearch(search), 300);
    return () => clearTimeout(t);
  }, [search]);

  const fetchTrips = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const params: any = {};
      if (statusFilter !== "all") params.status = statusFilter;
      if (debouncedSearch) params.search = debouncedSearch;
      const res = await tripsAPI.list(params);
      setTrips(res.data.results || []);
    } catch {
      setError("Failed to fetch trips. Please try again.");
    } finally {
      setLoading(false);
    }
  }, [statusFilter, debouncedSearch]);

  useEffect(() => { fetchTrips(); }, [fetchTrips]);

  useEffect(() => {
    vehiclesAPI.list().then((r) => setVehicles(r.data.results || []));
    driversAPI.list().then((r) => setDriversList(r.data.results || []));
  }, []);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement>) => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      setSubmitting(true);
      const payload: any = { ...form };
      if (!payload.vehicle) delete payload.vehicle;
      if (!payload.driver) delete payload.driver;
      if (payload.passenger_count) payload.passenger_count = Number(payload.passenger_count);
      await tripsAPI.create(payload);
      toast("success", "Trip created successfully");
      setShowCreate(false);
      setForm(emptyForm);
      fetchTrips();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to create trip");
    } finally {
      setSubmitting(false);
    }
  };

  const handleEdit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!editTrip) return;
    try {
      setSubmitting(true);
      const payload: any = { ...form };
      if (!payload.vehicle) delete payload.vehicle;
      if (!payload.driver) delete payload.driver;
      if (payload.passenger_count) payload.passenger_count = Number(payload.passenger_count);
      await tripsAPI.update(editTrip.id, payload);
      toast("success", "Trip updated successfully");
      setShowEdit(false);
      setEditTrip(null);
      setForm(emptyForm);
      fetchTrips();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to update trip");
    } finally {
      setSubmitting(false);
    }
  };

  const handleAction = async (action: "approve" | "start" | "end", id: string) => {
    try {
      setActionLoading(id);
      if (action === "approve") await tripsAPI.approve(id);
      else if (action === "start") await tripsAPI.start(id, {});
      else await tripsAPI.end(id, {});
      toast("success", `Trip ${action}d successfully`);
      fetchTrips();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || `Failed to ${action} trip`);
    } finally {
      setActionLoading(null);
    }
  };

  const openEdit = (trip: Trip) => {
    setEditTrip(trip);
    setForm({
      title: trip.title || "",
      purpose: trip.purpose || "",
      vehicle: trip.vehicle?.id || "",
      driver: trip.driver?.id || "",
      origin: trip.origin || "",
      destination: trip.destination || "",
      scheduled_start: trip.scheduled_start ? trip.scheduled_start.slice(0, 16) : "",
      scheduled_end: trip.scheduled_end ? trip.scheduled_end.slice(0, 16) : "",
      estimated_distance_km: trip.estimated_distance_km || "",
      estimated_fuel_liters: trip.estimated_fuel_liters || "",
      estimated_cost: trip.estimated_cost || "",
      passenger_count: trip.passenger_count?.toString() || "",
      cargo_description: trip.cargo_description || "",
      notes: trip.notes || "",
    });
    setShowEdit(true);
  };

  const openView = (trip: Trip) => {
    setViewTrip(trip);
    setShowView(true);
  };

  const statusConfig: Record<string, { color: string; icon: any }> = {
    pending: { color: "bg-amber-50 text-amber-700", icon: Clock },
    approved: { color: "bg-blue-50 text-blue-700", icon: CheckCircle },
    in_progress: { color: "bg-emerald-50 text-emerald-700", icon: ArrowUpRight },
    completed: { color: "bg-slate-100 text-slate-600", icon: CircleCheck },
    cancelled: { color: "bg-red-50 text-red-700", icon: XCircle },
  };

  const formatStatus = (s: string) => s.replace(/_/g, " ").replace(/\b\w/g, (c) => c.toUpperCase());

  const formFields = (
    <>
      <FormField label="Title" required>
        <FormInput name="title" value={form.title} onChange={handleChange} placeholder="Trip title" required />
      </FormField>
      <FormField label="Purpose">
        <FormInput name="purpose" value={form.purpose} onChange={handleChange} placeholder="Purpose of trip" />
      </FormField>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Vehicle">
          <FormSelect name="vehicle" value={form.vehicle} onChange={handleChange}>
            <option value="">Select vehicle</option>
            {vehicles.map((v) => (
              <option key={v.id} value={v.id}>{v.plate_number}{v.name ? ` — ${v.name}` : ""}</option>
            ))}
          </FormSelect>
        </FormField>
        <FormField label="Driver">
          <FormSelect name="driver" value={form.driver} onChange={handleChange}>
            <option value="">Select driver</option>
            {driversList.map((d) => (
              <option key={d.id} value={d.id}>{d.full_name || `${d.first_name} ${d.last_name}`}</option>
            ))}
          </FormSelect>
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Origin" required>
          <FormInput name="origin" value={form.origin} onChange={handleChange} placeholder="Origin" required />
        </FormField>
        <FormField label="Destination" required>
          <FormInput name="destination" value={form.destination} onChange={handleChange} placeholder="Destination" required />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Scheduled Start">
          <FormInput type="datetime-local" name="scheduled_start" value={form.scheduled_start} onChange={handleChange} />
        </FormField>
        <FormField label="Scheduled End">
          <FormInput type="datetime-local" name="scheduled_end" value={form.scheduled_end} onChange={handleChange} />
        </FormField>
      </div>
      <div className="grid grid-cols-3 gap-4">
        <FormField label="Est. Distance (km)">
          <FormInput type="number" name="estimated_distance_km" value={form.estimated_distance_km} onChange={handleChange} placeholder="0" />
        </FormField>
        <FormField label="Est. Fuel (L)">
          <FormInput type="number" name="estimated_fuel_liters" value={form.estimated_fuel_liters} onChange={handleChange} placeholder="0" />
        </FormField>
        <FormField label="Est. Cost">
          <FormInput type="number" name="estimated_cost" value={form.estimated_cost} onChange={handleChange} placeholder="0" />
        </FormField>
      </div>
      <FormField label="Passengers">
        <FormInput type="number" name="passenger_count" value={form.passenger_count} onChange={handleChange} placeholder="0" />
      </FormField>
      <FormField label="Cargo Description">
        <FormTextarea name="cargo_description" value={form.cargo_description} onChange={handleChange} rows={2} placeholder="Cargo details" />
      </FormField>
      <FormField label="Notes">
        <FormTextarea name="notes" value={form.notes} onChange={handleChange} rows={2} placeholder="Additional notes" />
      </FormField>
    </>
  );

  const detailRow = (label: string, value?: string | number | null) => (
    <div className="flex justify-between py-2 border-b border-slate-50 last:border-0">
      <span className="text-sm text-slate-500">{label}</span>
      <span className="text-sm font-medium text-slate-800">{value || "—"}</span>
    </div>
  );

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Trips</h1>
          <p className="text-sm text-slate-500 mt-1">Manage and track all trips</p>
        </div>
        <button
          onClick={() => { setForm(emptyForm); setShowCreate(true); }}
          className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white rounded-xl hover:bg-blue-700 text-sm font-semibold shadow-sm transition-colors"
        >
          <Plus className="w-4 h-4" /> New Trip
        </button>
      </div>

      <div className="flex items-center gap-2 flex-wrap">
        {["all", "pending", "approved", "in_progress", "completed", "cancelled"].map((s) => (
          <button
            key={s}
            onClick={() => setStatusFilter(s)}
            className={`px-4 py-2 rounded-xl text-sm font-medium transition-all ${
              statusFilter === s ? "bg-blue-600 text-white" : "bg-white text-slate-600 border border-slate-200 hover:bg-slate-50"
            }`}
          >
            {formatStatus(s)}
          </button>
        ))}
      </div>

      <div className="relative">
        <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-[18px] h-[18px] text-slate-400" />
        <input
          type="text"
          placeholder="Search trips..."
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          className="w-full pl-11 pr-4 py-2.5 bg-white border border-slate-200 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
        />
      </div>

      {loading ? (
        <div className="flex items-center justify-center h-64">
          <Loader2 className="w-8 h-8 text-blue-600 animate-spin" />
        </div>
      ) : error ? (
        <div className="flex flex-col items-center justify-center h-64 gap-4">
          <AlertTriangle className="w-12 h-12 text-amber-500" />
          <p className="text-slate-600">{error}</p>
          <button onClick={fetchTrips} className="px-4 py-2 bg-blue-600 text-white rounded-xl hover:bg-blue-700 text-sm font-semibold">
            Retry
          </button>
        </div>
      ) : trips.length === 0 ? (
        <div className="text-center py-20">
          <MapPin className="w-12 h-12 text-slate-300 mx-auto mb-3" />
          <p className="text-sm text-slate-500">No trips found.</p>
        </div>
      ) : (
        <div className="space-y-3">
          {trips.map((trip) => {
            const config = statusConfig[trip.status] || statusConfig.pending;
            const IconComp = config.icon;
            const driverName = trip.driver ? `${trip.driver.first_name} ${trip.driver.last_name}` : "Unassigned";
            const vehiclePlate = trip.vehicle?.plate_number || "N/A";
            const scheduled = trip.scheduled_start
              ? new Date(trip.scheduled_start).toLocaleDateString("en-US", { month: "short", day: "numeric", hour: "2-digit", minute: "2-digit" })
              : "Not scheduled";
            const isBusy = actionLoading === trip.id;

            return (
              <div key={trip.id} className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm hover:shadow-md transition-shadow">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-4">
                    <div className="flex flex-col items-center gap-1">
                      <div className="w-3 h-3 rounded-full bg-emerald-500" />
                      <div className="w-0.5 h-8 bg-slate-200" />
                      <div className="w-3 h-3 rounded-full bg-red-400" />
                    </div>
                    <div>
                      <p className="font-semibold text-slate-800">{trip.origin} → {trip.destination}</p>
                      <p className="text-sm text-slate-500 mt-0.5">
                        {trip.trip_number}{trip.title ? ` • ${trip.title}` : ""} • {vehiclePlate}
                      </p>
                    </div>
                  </div>
                  <div className="flex items-center gap-4">
                    <div className="text-right">
                      <p className="text-sm font-medium text-slate-700">{driverName}</p>
                      <p className="text-xs text-slate-400">{scheduled}</p>
                    </div>
                    <span className={`inline-flex items-center gap-1.5 px-3 py-1.5 text-xs font-semibold rounded-lg ${config.color}`}>
                      <IconComp className="w-3.5 h-3.5" />
                      {formatStatus(trip.status)}
                    </span>
                    <div className="flex items-center gap-1">
                      {trip.status === "pending" && (
                        <>
                          <button
                            disabled={isBusy}
                            onClick={() => handleAction("approve", trip.id)}
                            className="p-2 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors"
                            title="Approve"
                          >
                            {isBusy ? <Loader2 className="w-4 h-4 animate-spin" /> : <CheckCircle className="w-4 h-4" />}
                          </button>
                          <button
                            onClick={() => openEdit(trip)}
                            className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors"
                            title="Edit"
                          >
                            <Pencil className="w-4 h-4" />
                          </button>
                          <button
                            onClick={() => openView(trip)}
                            className="p-2 text-slate-400 hover:text-amber-600 hover:bg-amber-50 rounded-lg transition-colors"
                            title="Cancel"
                          >
                            <XCircle className="w-4 h-4" />
                          </button>
                        </>
                      )}
                      {trip.status === "approved" && (
                        <>
                          <button
                            disabled={isBusy}
                            onClick={() => handleAction("start", trip.id)}
                            className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors"
                            title="Start"
                          >
                            {isBusy ? <Loader2 className="w-4 h-4 animate-spin" /> : <Play className="w-4 h-4" />}
                          </button>
                          <button
                            onClick={() => openEdit(trip)}
                            className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors"
                            title="Edit"
                          >
                            <Pencil className="w-4 h-4" />
                          </button>
                        </>
                      )}
                      {trip.status === "in_progress" && (
                        <>
                          <button
                            disabled={isBusy}
                            onClick={() => handleAction("end", trip.id)}
                            className="p-2 text-slate-400 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors"
                            title="End"
                          >
                            {isBusy ? <Loader2 className="w-4 h-4 animate-spin" /> : <StopCircle className="w-4 h-4" />}
                          </button>
                          <button
                            onClick={() => openEdit(trip)}
                            className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors"
                            title="Edit"
                          >
                            <Pencil className="w-4 h-4" />
                          </button>
                        </>
                      )}
                      {(trip.status === "completed" || trip.status === "cancelled") && (
                        <button
                          onClick={() => openView(trip)}
                          className="p-2 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors"
                          title="View"
                        >
                          <Eye className="w-4 h-4" />
                        </button>
                      )}
                    </div>
                  </div>
                </div>
              </div>
            );
          })}
        </div>
      )}

      {/* Create Modal */}
      <Modal isOpen={showCreate} onClose={() => setShowCreate(false)} title="New Trip" size="lg">
        <form onSubmit={handleCreate} className="space-y-4">
          {formFields}
          <div className="flex justify-end gap-3 pt-2">
            <button type="button" onClick={() => setShowCreate(false)} className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors">
              Cancel
            </button>
            <button type="submit" disabled={submitting} className="px-4 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50">
              {submitting ? <Loader2 className="w-4 h-4 animate-spin inline" /> : "Create Trip"}
            </button>
          </div>
        </form>
      </Modal>

      {/* Edit Modal */}
      <Modal isOpen={showEdit} onClose={() => { setShowEdit(false); setEditTrip(null); }} title="Edit Trip" size="lg">
        <form onSubmit={handleEdit} className="space-y-4">
          {formFields}
          <div className="flex justify-end gap-3 pt-2">
            <button type="button" onClick={() => { setShowEdit(false); setEditTrip(null); }} className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors">
              Cancel
            </button>
            <button type="submit" disabled={submitting} className="px-4 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50">
              {submitting ? <Loader2 className="w-4 h-4 animate-spin inline" /> : "Save Changes"}
            </button>
          </div>
        </form>
      </Modal>

      {/* View Modal */}
      <Modal isOpen={showView} onClose={() => { setShowView(false); setViewTrip(null); }} title="Trip Details" size="lg">
        {viewTrip && (
          <div className="space-y-1">
            {detailRow("Trip Number", viewTrip.trip_number)}
            {detailRow("Title", viewTrip.title)}
            {detailRow("Purpose", viewTrip.purpose)}
            {detailRow("Origin", viewTrip.origin)}
            {detailRow("Destination", viewTrip.destination)}
            {detailRow("Driver", viewTrip.driver ? `${viewTrip.driver.first_name} ${viewTrip.driver.last_name}` : null)}
            {detailRow("Vehicle", viewTrip.vehicle?.plate_number)}
            {detailRow("Status", formatStatus(viewTrip.status))}
            {detailRow("Scheduled Start", viewTrip.scheduled_start ? new Date(viewTrip.scheduled_start).toLocaleString() : null)}
            {detailRow("Scheduled End", viewTrip.scheduled_end ? new Date(viewTrip.scheduled_end).toLocaleString() : null)}
            {detailRow("Est. Distance (km)", viewTrip.estimated_distance_km)}
            {detailRow("Est. Fuel (L)", viewTrip.estimated_fuel_liters)}
            {detailRow("Est. Cost", viewTrip.estimated_cost)}
            {detailRow("Actual Cost", viewTrip.actual_cost)}
            {detailRow("Passengers", viewTrip.passenger_count)}
            {detailRow("Cargo", viewTrip.cargo_description)}
            {detailRow("Notes", viewTrip.notes)}
          </div>
        )}
      </Modal>
    </div>
  );
}
