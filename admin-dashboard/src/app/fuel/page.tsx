"use client";

import { useState, useEffect, useCallback, useMemo } from "react";
import { Fuel, Check, X, Clock, Droplets, TrendingUp, Loader2, AlertCircle, Eye, Search } from "lucide-react";
import { fuelAPI } from "@/lib/api";
import { Modal } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface FuelRequest {
  id: string;
  request_number: string;
  driver: { first_name: string; last_name: string } | null;
  vehicle: { id: string; plate_number: string } | null;
  fuel_station: { id: string; name: string } | null;
  fuel_type: string;
  requested_liters: number;
  approved_liters: number | null;
  price_per_liter: number | null;
  total_amount: number | null;
  odometer_reading: number | null;
  status: "pending" | "approved" | "rejected" | "completed";
  notes: string;
  created_at: string;
}

interface FuelStats {
  total_liters?: number;
  pending_count?: number;
  avg_cost_per_liter?: number;
  [key: string]: any;
}

export default function FuelPage() {
  const { toast } = useToast();
  const [requests, setRequests] = useState<FuelRequest[]>([]);
  const [stats, setStats] = useState<FuelStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [statusFilter, setStatusFilter] = useState("all");
  const [searchQuery, setSearchQuery] = useState("");
  const [actionLoading, setActionLoading] = useState<string | null>(null);

  const [showDetailModal, setShowDetailModal] = useState(false);
  const [selectedRequest, setSelectedRequest] = useState<FuelRequest | null>(null);

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const params: any = {};
      if (statusFilter !== "all") params.status = statusFilter;

      const [requestsRes, statsRes] = await Promise.allSettled([
        fuelAPI.listRequests(params),
        fuelAPI.getStats(),
      ]);

      if (requestsRes.status === "fulfilled") {
        const data = requestsRes.value.data;
        setRequests(data.results ?? data);
      } else {
        throw new Error("Failed to load fuel requests");
      }

      if (statsRes.status === "fulfilled") {
        setStats(statsRes.value.data);
      }
    } catch (err: any) {
      setError(err?.response?.data?.detail || err.message || "Something went wrong");
    } finally {
      setLoading(false);
    }
  }, [statusFilter]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  const filteredRequests = useMemo(() => {
    if (!searchQuery.trim()) return requests;
    const q = searchQuery.toLowerCase();
    return requests.filter((r) => {
      const dName = r.driver ? `${r.driver.first_name} ${r.driver.last_name}`.toLowerCase() : "";
      const plate = r.vehicle?.plate_number?.toLowerCase() || "";
      const station = typeof r.fuel_station === "object" && r.fuel_station ? r.fuel_station.name.toLowerCase() : "";
      return dName.includes(q) || plate.includes(q) || station.includes(q) || r.request_number?.toLowerCase().includes(q);
    });
  }, [requests, searchQuery]);

  const handleApprove = async (id: string) => {
    setActionLoading(id);
    try {
      await fuelAPI.approveRequest(id);
      toast("success", "Fuel request approved");
      await fetchData();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to approve request");
    } finally {
      setActionLoading(null);
    }
  };

  const handleReject = async (id: string) => {
    setActionLoading(id);
    try {
      await fuelAPI.rejectRequest(id);
      toast("success", "Fuel request rejected");
      await fetchData();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to reject request");
    } finally {
      setActionLoading(null);
    }
  };

  const driverName = (r: FuelRequest) =>
    r.driver ? `${r.driver.first_name} ${r.driver.last_name}` : "\u2014";

  const vehiclePlate = (r: FuelRequest) =>
    r.vehicle?.plate_number ?? "\u2014";

  const stationName = (r: FuelRequest) =>
    r.fuel_station?.name ?? "\u2014";

  const openDetail = (req: FuelRequest) => {
    setSelectedRequest(req);
    setShowDetailModal(true);
  };

  const formatCost = (cost: number | null) =>
    cost != null ? `${cost.toLocaleString()} ETB` : "\u2014";

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Fuel Management</h1>
          <p className="text-sm text-slate-500 mt-1">Review and manage fuel requests</p>
        </div>
      </div>

      {error && (
        <div className="flex items-center gap-2 p-4 bg-red-50 border border-red-200 rounded-2xl text-red-700 text-sm">
          <AlertCircle className="w-4 h-4 flex-shrink-0" />
          <span>{error}</span>
          <button onClick={fetchData} className="ml-auto text-red-600 underline text-xs">Retry</button>
        </div>
      )}

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-3 rounded-xl bg-blue-50"><Droplets className="w-5 h-5 text-blue-600" /></div>
            <div><p className="text-xs text-slate-500">Total Consumed</p><p className="text-xl font-bold text-slate-900">{stats?.total_liters ?? "\u2014"} L</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-3 rounded-xl bg-amber-50"><Clock className="w-5 h-5 text-amber-600" /></div>
            <div><p className="text-xs text-slate-500">Pending Requests</p><p className="text-xl font-bold text-slate-900">{stats?.pending_count ?? "\u2014"}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-3 rounded-xl bg-emerald-50"><TrendingUp className="w-5 h-5 text-emerald-600" /></div>
            <div><p className="text-xs text-slate-500">Avg Cost/Liter</p><p className="text-xl font-bold text-slate-900">{stats?.avg_cost_per_liter ?? "\u2014"} ETB</p></div>
          </div>
        </div>
      </div>

      <div className="flex items-center justify-between gap-4">
        <div className="flex gap-2">
          {["all", "pending", "approved", "rejected"].map((status) => (
            <button key={status} onClick={() => setStatusFilter(status)}
              className={`px-4 py-2 rounded-xl text-sm font-medium transition-all ${statusFilter === status ? "bg-blue-600 text-white" : "bg-white text-slate-600 border border-slate-200 hover:bg-slate-50"}`}>
              {status.replace(/\b\w/g, l => l.toUpperCase())}
            </button>
          ))}
        </div>
        <div className="relative">
          <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
          <input
            type="text"
            placeholder="Search by driver, vehicle, station..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-9 pr-4 py-2 rounded-xl border border-slate-200 text-sm text-slate-700 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-white w-72"
          />
        </div>
      </div>

      {loading ? (
        <div className="flex items-center justify-center py-20">
          <Loader2 className="w-6 h-6 text-blue-600 animate-spin" />
          <span className="ml-2 text-sm text-slate-500">Loading fuel requests...</span>
        </div>
      ) : (
        <div className="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
          <table className="w-full">
            <thead className="bg-slate-50/80">
              <tr>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Driver</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Vehicle</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Liters</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Station</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Status</th>
                <th className="px-6 py-3.5 text-right text-xs font-semibold text-slate-500 uppercase tracking-wider">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {filteredRequests.length === 0 ? (
                <tr>
                  <td colSpan={6} className="px-6 py-12 text-center text-sm text-slate-400">No fuel requests found</td>
                </tr>
              ) : (
                filteredRequests.map((req) => (
                  <tr key={req.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-6 py-4"><span className="text-sm font-medium text-slate-800">{driverName(req)}</span></td>
                    <td className="px-6 py-4"><span className="text-sm text-slate-600 font-mono">{vehiclePlate(req)}</span></td>
                    <td className="px-6 py-4"><span className="text-sm font-semibold text-slate-800">{req.requested_liters}L</span></td>
                    <td className="px-6 py-4"><span className="text-sm text-slate-600">{stationName(req)}</span></td>
                    <td className="px-6 py-4">
                      <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${
                        req.status === "pending" ? "bg-amber-50 text-amber-700" :
                        req.status === "approved" ? "bg-emerald-50 text-emerald-700" :
                        req.status === "completed" ? "bg-blue-50 text-blue-700" : "bg-red-50 text-red-700"
                      }`}>{req.status.replace(/\b\w/g, l => l.toUpperCase())}</span>
                    </td>
                    <td className="px-6 py-4 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <button onClick={() => openDetail(req)} className="p-2 text-slate-500 bg-slate-50 hover:bg-slate-100 rounded-lg transition-colors">
                          <Eye className="w-4 h-4" />
                        </button>
                        {req.status === "pending" && (
                          <>
                            <button disabled={actionLoading === req.id}
                              onClick={() => handleApprove(req.id)}
                              className="p-2 text-emerald-600 bg-emerald-50 hover:bg-emerald-100 rounded-lg transition-colors disabled:opacity-50">
                              {actionLoading === req.id ? <Loader2 className="w-4 h-4 animate-spin" /> : <Check className="w-4 h-4" />}
                            </button>
                            <button disabled={actionLoading === req.id}
                              onClick={() => handleReject(req.id)}
                              className="p-2 text-red-600 bg-red-50 hover:bg-red-100 rounded-lg transition-colors disabled:opacity-50">
                              {actionLoading === req.id ? <Loader2 className="w-4 h-4 animate-spin" /> : <X className="w-4 h-4" />}
                            </button>
                          </>
                        )}
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      )}

      <Modal isOpen={showDetailModal} onClose={() => { setShowDetailModal(false); setSelectedRequest(null); }} title="Fuel Request Details" size="lg">
        {selectedRequest && (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-slate-500">Request Number</p>
                <p className="text-sm font-semibold text-slate-800">{selectedRequest.request_number}</p>
              </div>
              <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${
                selectedRequest.status === "pending" ? "bg-amber-50 text-amber-700" :
                selectedRequest.status === "approved" ? "bg-emerald-50 text-emerald-700" :
                selectedRequest.status === "completed" ? "bg-blue-50 text-blue-700" : "bg-red-50 text-red-700"
              }`}>{selectedRequest.status.replace(/\b\w/g, l => l.toUpperCase())}</span>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Driver</p><p className="text-sm font-medium text-slate-800">{driverName(selectedRequest)}</p></div>
              <div><p className="text-xs text-slate-500">Vehicle</p><p className="text-sm text-slate-700 font-mono">{vehiclePlate(selectedRequest)}</p></div>
            </div>
            <div className="grid grid-cols-3 gap-4">
              <div><p className="text-xs text-slate-500">Requested Liters</p><p className="text-sm font-semibold text-slate-800">{selectedRequest.requested_liters}L</p></div>
              <div><p className="text-xs text-slate-500">Approved Liters</p><p className="text-sm text-slate-700">{selectedRequest.approved_liters != null ? `${selectedRequest.approved_liters}L` : "\u2014"}</p></div>
              <div><p className="text-xs text-slate-500">Fuel Type</p><p className="text-sm text-slate-700">{selectedRequest.fuel_type || "\u2014"}</p></div>
            </div>
            <div className="grid grid-cols-3 gap-4">
              <div><p className="text-xs text-slate-500">Price/Liter</p><p className="text-sm text-slate-700">{formatCost(selectedRequest.price_per_liter)}</p></div>
              <div><p className="text-xs text-slate-500">Total Amount</p><p className="text-sm font-semibold text-slate-800">{formatCost(selectedRequest.total_amount)}</p></div>
              <div><p className="text-xs text-slate-500">Odometer</p><p className="text-sm text-slate-700">{selectedRequest.odometer_reading != null ? `${selectedRequest.odometer_reading.toLocaleString()} km` : "\u2014"}</p></div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Fuel Station</p><p className="text-sm text-slate-700">{stationName(selectedRequest)}</p></div>
              <div><p className="text-xs text-slate-500">Created At</p><p className="text-sm text-slate-700">{new Date(selectedRequest.created_at).toLocaleString()}</p></div>
            </div>
            {selectedRequest.notes && <div><p className="text-xs text-slate-500">Notes</p><p className="text-sm text-slate-700">{selectedRequest.notes}</p></div>}
          </div>
        )}
      </Modal>
    </div>
  );
}
