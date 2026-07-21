"use client";

import { useState, useEffect, useCallback } from "react";
import { Wrench, Check, X, AlertTriangle, Clock, CheckCircle, Loader2, Plus, Eye, Search } from "lucide-react";
import { maintenanceAPI, vehiclesAPI } from "@/lib/api";
import api from "@/lib/api";
import { Modal, FormField, FormInput, FormSelect, FormTextarea } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface MaintenanceRequest {
  id: string;
  request_number: string;
  vehicle: { id: string; plate_number: string } | null;
  requested_by: { first_name: string; last_name: string } | null;
  maintenance_type: string;
  priority: string;
  title: string;
  description: string;
  odometer_reading: number | null;
  garage: { id: string; name: string } | null;
  status: string;
  estimated_cost: number | null;
  actual_cost: number | null;
  notes: string;
  created_at: string;
}

interface Vehicle {
  id: string;
  plate_number: string;
}

const emptyForm = {
  title: "",
  description: "",
  vehicle: "",
  maintenance_type: "preventive",
  priority: "medium",
  odometer_reading: "",
  estimated_cost: "",
  notes: "",
};

const priorityConfig: Record<string, string> = {
  low: "bg-blue-50 text-blue-700",
  medium: "bg-amber-50 text-amber-700",
  high: "bg-orange-50 text-orange-700",
  critical: "bg-red-50 text-red-700",
};

const statusConfig: Record<string, string> = {
  pending: "bg-amber-50 text-amber-700",
  approved: "bg-blue-50 text-blue-700",
  in_progress: "bg-purple-50 text-purple-700",
  completed: "bg-emerald-50 text-emerald-700",
  cancelled: "bg-red-50 text-red-700",
};

export default function MaintenancePage() {
  const { toast } = useToast();
  const [requests, setRequests] = useState<MaintenanceRequest[]>([]);
  const [statusFilter, setStatusFilter] = useState("all");
  const [searchQuery, setSearchQuery] = useState("");
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [actionLoading, setActionLoading] = useState<string | null>(null);

  const [vehicles, setVehicles] = useState<Vehicle[]>([]);

  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showDetailModal, setShowDetailModal] = useState(false);
  const [showRejectDialog, setShowRejectDialog] = useState(false);
  const [selectedRequest, setSelectedRequest] = useState<MaintenanceRequest | null>(null);

  const [createForm, setCreateForm] = useState(emptyForm);
  const [rejectReason, setRejectReason] = useState("");
  const [formLoading, setFormLoading] = useState(false);
  const [formErrors, setFormErrors] = useState<Record<string, string>>({});

  const fetchRequests = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const params: any = {};
      if (statusFilter !== "all") params.status = statusFilter;
      if (searchQuery) params.search = searchQuery;

      const response = await maintenanceAPI.listRequests(params);
      setRequests(response.data.results || response.data);
    } catch {
      setError("Failed to load maintenance requests. Please try again.");
    } finally {
      setLoading(false);
    }
  }, [statusFilter, searchQuery]);

  useEffect(() => {
    fetchRequests();
  }, [fetchRequests]);

  useEffect(() => {
    vehiclesAPI.list().then((r) => setVehicles(r.data.results ?? r.data)).catch(() => {});
  }, []);

  const handleCreate = async () => {
    const errors: Record<string, string> = {};
    if (!createForm.title.trim()) errors.title = "Title is required";
    if (!createForm.vehicle) errors.vehicle = "Vehicle is required";
    setFormErrors(errors);
    if (Object.keys(errors).length > 0) return;

    setFormLoading(true);
    try {
      await api.post("/maintenance/requests/", {
        title: createForm.title,
        description: createForm.description,
        vehicle: createForm.vehicle,
        maintenance_type: createForm.maintenance_type,
        priority: createForm.priority,
        odometer_reading: createForm.odometer_reading ? Number(createForm.odometer_reading) : null,
        estimated_cost: createForm.estimated_cost ? Number(createForm.estimated_cost) : null,
        notes: createForm.notes,
      });
      toast("success", "Maintenance request created successfully");
      setShowCreateModal(false);
      setCreateForm(emptyForm);
      setFormErrors({});
      await fetchRequests();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to create request");
    } finally {
      setFormLoading(false);
    }
  };

  const handleApprove = async (id: string) => {
    setActionLoading(id);
    try {
      await maintenanceAPI.approveRequest(id);
      toast("success", "Request approved successfully");
      await fetchRequests();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to approve request");
    } finally {
      setActionLoading(null);
    }
  };

  const handleReject = async () => {
    if (!selectedRequest) return;
    setActionLoading(selectedRequest.id);
    try {
      await api.post(`/maintenance/requests/${selectedRequest.id}/reject/`, { reason: rejectReason });
      toast("success", "Request rejected");
      setShowRejectDialog(false);
      setSelectedRequest(null);
      setRejectReason("");
      await fetchRequests();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to reject request");
    } finally {
      setActionLoading(null);
    }
  };

  const openReject = (req: MaintenanceRequest) => {
    setSelectedRequest(req);
    setRejectReason("");
    setShowRejectDialog(true);
  };

  const openDetail = (req: MaintenanceRequest) => {
    setSelectedRequest(req);
    setShowDetailModal(true);
  };

  const formatCost = (cost: number | null) =>
    cost != null ? `${cost.toLocaleString()} ETB` : "\u2014";

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Maintenance</h1>
          <p className="text-sm text-slate-500 mt-1">Track and manage vehicle maintenance</p>
        </div>
        <button onClick={() => { setCreateForm(emptyForm); setFormErrors({}); setShowCreateModal(true); }} className="flex items-center gap-2 px-4 py-2.5 bg-blue-600 text-white rounded-xl text-sm font-medium hover:bg-blue-700 transition-colors shadow-sm">
          <Plus className="w-4 h-4" />
          New Request
        </button>
      </div>

      {error && (
        <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-xl text-sm">
          {error}
          <button onClick={fetchRequests} className="ml-2 underline">Retry</button>
        </div>
      )}

      <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
        <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded-xl bg-amber-50"><Clock className="w-5 h-5 text-amber-600" /></div>
            <div><p className="text-xs text-slate-500">Pending</p><p className="text-xl font-bold text-slate-900">{requests.filter(r => r.status === "pending").length}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded-xl bg-blue-50"><Wrench className="w-5 h-5 text-blue-600" /></div>
            <div><p className="text-xs text-slate-500">In Progress</p><p className="text-xl font-bold text-slate-900">{requests.filter(r => r.status === "in_progress").length}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded-xl bg-emerald-50"><CheckCircle className="w-5 h-5 text-emerald-600" /></div>
            <div><p className="text-xs text-slate-500">Completed</p><p className="text-xl font-bold text-slate-900">{requests.filter(r => r.status === "completed").length}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-2.5 rounded-xl bg-red-50"><AlertTriangle className="w-5 h-5 text-red-600" /></div>
            <div><p className="text-xs text-slate-500">Critical</p><p className="text-xl font-bold text-slate-900">{requests.filter(r => r.priority === "critical").length}</p></div>
          </div>
        </div>
      </div>

      <div className="flex items-center justify-between gap-4">
        <div className="flex gap-2">
          {["all", "pending", "in_progress", "completed"].map((status) => (
            <button key={status} onClick={() => setStatusFilter(status)}
              className={`px-4 py-2 rounded-xl text-sm font-medium transition-all ${statusFilter === status ? "bg-blue-600 text-white" : "bg-white text-slate-600 border border-slate-200 hover:bg-slate-50"}`}>
              {status.replace("_", " ").replace(/\b\w/g, l => l.toUpperCase())}
            </button>
          ))}
        </div>
        <div className="relative">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            placeholder="Search requests..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-9 pr-4 py-2 rounded-xl border border-slate-200 text-sm text-slate-700 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-white w-64"
          />
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center py-16">
          <Loader2 className="w-8 h-8 text-blue-600 animate-spin" />
        </div>
      ) : requests.length === 0 ? (
        <div className="text-center py-16 text-slate-500">
          <Wrench className="w-12 h-12 mx-auto mb-3 text-slate-300" />
          <p className="text-lg font-medium text-slate-400">No maintenance requests found</p>
        </div>
      ) : (
        <div className="space-y-3">
          {requests.map((req) => (
            <div key={req.id} className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm hover:shadow-md transition-shadow">
              <div className="flex items-center justify-between">
                <div className="flex items-center gap-4">
                  <div className={`p-3 rounded-xl ${req.priority === "critical" ? "bg-red-50" : req.priority === "high" ? "bg-orange-50" : "bg-slate-50"}`}>
                    <Wrench className={`w-5 h-5 ${req.priority === "critical" ? "text-red-600" : req.priority === "high" ? "text-orange-600" : "text-slate-600"}`} />
                  </div>
                  <div>
                    <p className="font-semibold text-slate-800">{req.title}</p>
                    <p className="text-sm text-slate-500 mt-0.5">
                      {req.vehicle?.plate_number || "Unknown"} &bull; {req.maintenance_type?.replace(/\b\w/g, (l: string) => l.toUpperCase()) || "N/A"} &bull; {req.request_number}
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-3">
                  <span className="text-sm font-semibold text-slate-700">{formatCost(req.estimated_cost)}</span>
                  <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${priorityConfig[req.priority] || ""}`}>
                    {req.priority.replace(/\b\w/g, (l: string) => l.toUpperCase())}
                  </span>
                  <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${statusConfig[req.status] || ""}`}>
                    {req.status.replace("_", " ").replace(/\b\w/g, (l: string) => l.toUpperCase())}
                  </span>
                  <div className="flex items-center gap-1.5">
                    <button onClick={() => openDetail(req)} className="p-2 text-slate-500 bg-slate-50 hover:bg-slate-100 rounded-lg transition-colors">
                      <Eye className="w-4 h-4" />
                    </button>
                    {req.status === "pending" && (
                      <>
                        <button
                          onClick={() => handleApprove(req.id)}
                          disabled={actionLoading === req.id}
                          className={`p-2 rounded-lg transition-colors ${actionLoading === req.id ? "text-slate-400 bg-slate-100" : "text-emerald-600 bg-emerald-50 hover:bg-emerald-100"}`}>
                          {actionLoading === req.id ? <Loader2 className="w-4 h-4 animate-spin" /> : <Check className="w-4 h-4" />}
                        </button>
                        <button
                          onClick={() => openReject(req)}
                          disabled={actionLoading === req.id}
                          className="p-2 text-red-600 bg-red-50 hover:bg-red-100 rounded-lg transition-colors disabled:opacity-50">
                          <X className="w-4 h-4" />
                        </button>
                      </>
                    )}
                  </div>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}

      <Modal isOpen={showCreateModal} onClose={() => setShowCreateModal(false)} title="New Maintenance Request" size="lg" loading={formLoading}>
        <div className="space-y-4">
          <FormField label="Title" required error={formErrors.title}>
            <FormInput placeholder="Request title" value={createForm.title} onChange={(e) => setCreateForm({ ...createForm, title: e.target.value })} />
          </FormField>
          <FormField label="Description">
            <FormTextarea rows={3} placeholder="Description" value={createForm.description} onChange={(e) => setCreateForm({ ...createForm, description: e.target.value })} />
          </FormField>
          <FormField label="Vehicle" required error={formErrors.vehicle}>
            <FormSelect value={createForm.vehicle} onChange={(e) => setCreateForm({ ...createForm, vehicle: e.target.value })}>
              <option value="">Select vehicle</option>
              {vehicles.map((v) => (
                <option key={v.id} value={v.id}>{v.plate_number}</option>
              ))}
            </FormSelect>
          </FormField>
          <div className="grid grid-cols-2 gap-4">
            <FormField label="Maintenance Type">
              <FormSelect value={createForm.maintenance_type} onChange={(e) => setCreateForm({ ...createForm, maintenance_type: e.target.value })}>
                <option value="preventive">Preventive</option>
                <option value="corrective">Corrective</option>
                <option value="emergency">Emergency</option>
              </FormSelect>
            </FormField>
            <FormField label="Priority">
              <FormSelect value={createForm.priority} onChange={(e) => setCreateForm({ ...createForm, priority: e.target.value })}>
                <option value="low">Low</option>
                <option value="medium">Medium</option>
                <option value="high">High</option>
                <option value="critical">Critical</option>
              </FormSelect>
            </FormField>
          </div>
          <div className="grid grid-cols-2 gap-4">
            <FormField label="Odometer Reading">
              <FormInput type="number" placeholder="km" value={createForm.odometer_reading} onChange={(e) => setCreateForm({ ...createForm, odometer_reading: e.target.value })} />
            </FormField>
            <FormField label="Estimated Cost">
              <FormInput type="number" step="0.01" placeholder="ETB" value={createForm.estimated_cost} onChange={(e) => setCreateForm({ ...createForm, estimated_cost: e.target.value })} />
            </FormField>
          </div>
          <FormField label="Notes">
            <FormTextarea rows={2} placeholder="Additional notes" value={createForm.notes} onChange={(e) => setCreateForm({ ...createForm, notes: e.target.value })} />
          </FormField>
        </div>
        <div className="flex justify-end gap-3 mt-6 pt-4 border-t border-slate-100">
          <button onClick={() => setShowCreateModal(false)} className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors">Cancel</button>
          <button onClick={handleCreate} disabled={formLoading} className="px-4 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50">
            {formLoading ? <Loader2 className="w-4 h-4 animate-spin inline" /> : "Create Request"}
          </button>
        </div>
      </Modal>

      <Modal isOpen={showDetailModal} onClose={() => { setShowDetailModal(false); setSelectedRequest(null); }} title="Request Details" size="lg">
        {selectedRequest && (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-slate-500">Request Number</p>
                <p className="text-sm font-semibold text-slate-800">{selectedRequest.request_number}</p>
              </div>
              <div className="flex gap-2">
                <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${statusConfig[selectedRequest.status] || ""}`}>
                  {selectedRequest.status.replace("_", " ").replace(/\b\w/g, (l: string) => l.toUpperCase())}
                </span>
                <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${priorityConfig[selectedRequest.priority] || ""}`}>
                  {selectedRequest.priority.replace(/\b\w/g, (l: string) => l.toUpperCase())}
                </span>
              </div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Title</p><p className="text-sm font-medium text-slate-800">{selectedRequest.title}</p></div>
              <div><p className="text-xs text-slate-500">Type</p><p className="text-sm text-slate-700">{selectedRequest.maintenance_type?.replace(/\b\w/g, (l: string) => l.toUpperCase())}</p></div>
            </div>
            {selectedRequest.description && <div><p className="text-xs text-slate-500">Description</p><p className="text-sm text-slate-700">{selectedRequest.description}</p></div>}
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Vehicle</p><p className="text-sm text-slate-700 font-mono">{selectedRequest.vehicle?.plate_number || "\u2014"}</p></div>
              <div><p className="text-xs text-slate-500">Requested By</p><p className="text-sm text-slate-700">{selectedRequest.requested_by ? `${selectedRequest.requested_by.first_name} ${selectedRequest.requested_by.last_name}` : "\u2014"}</p></div>
            </div>
            <div className="grid grid-cols-3 gap-4">
              <div><p className="text-xs text-slate-500">Odometer</p><p className="text-sm text-slate-700">{selectedRequest.odometer_reading != null ? `${selectedRequest.odometer_reading.toLocaleString()} km` : "\u2014"}</p></div>
              <div><p className="text-xs text-slate-500">Estimated Cost</p><p className="text-sm text-slate-700">{formatCost(selectedRequest.estimated_cost)}</p></div>
              <div><p className="text-xs text-slate-500">Actual Cost</p><p className="text-sm text-slate-700">{formatCost(selectedRequest.actual_cost)}</p></div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Garage</p><p className="text-sm text-slate-700">{selectedRequest.garage?.name || "\u2014"}</p></div>
              <div><p className="text-xs text-slate-500">Created At</p><p className="text-sm text-slate-700">{new Date(selectedRequest.created_at).toLocaleString()}</p></div>
            </div>
            {selectedRequest.notes && <div><p className="text-xs text-slate-500">Notes</p><p className="text-sm text-slate-700">{selectedRequest.notes}</p></div>}
          </div>
        )}
      </Modal>

      <Modal isOpen={showRejectDialog} onClose={() => { setShowRejectDialog(false); setSelectedRequest(null); setRejectReason(""); }} title="Reject Request" size="sm">
        <p className="text-sm text-slate-600 mb-4">Provide a reason for rejecting &quot;{selectedRequest?.title}&quot;</p>
        <FormTextarea rows={3} placeholder="Rejection reason..." value={rejectReason} onChange={(e) => setRejectReason(e.target.value)} />
        <div className="flex justify-end gap-3 mt-6">
          <button onClick={() => { setShowRejectDialog(false); setSelectedRequest(null); setRejectReason(""); }} className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors">Cancel</button>
          <button onClick={handleReject} disabled={actionLoading === selectedRequest?.id} className="px-4 py-2.5 text-sm font-semibold text-white bg-amber-600 hover:bg-amber-700 rounded-xl transition-colors disabled:opacity-50">
            {actionLoading === selectedRequest?.id ? <Loader2 className="w-4 h-4 animate-spin inline" /> : "Reject"}
          </button>
        </div>
      </Modal>
    </div>
  );
}
