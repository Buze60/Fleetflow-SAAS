"use client";

import { useState, useEffect } from "react";
import { BarChart3, Fuel, Users, Wrench, Car, TrendingUp, Download, Calendar, Loader2, CheckCircle2 } from "lucide-react";
import api, { aiAPI, vehiclesAPI, driversAPI, tripsAPI, fuelAPI, expensesAPI } from "@/lib/api";
import { useToast } from "@/components/ui/toast";
import { Modal, FormField, FormSelect, FormInput } from "@/components/ui/modal";

interface ReportDef {
  id: string;
  title: string;
  description: string;
  icon: any;
  color: string;
  type: string;
  statsEndpoint?: () => Promise<any>;
}

interface GeneratedReport {
  id: string;
  title: string;
  description: string;
  report_type: string;
  generated_at: string;
  data?: any;
}

const BUILTIN_REPORTS: ReportDef[] = [
  { id: "fuel", title: "Fuel Consumption", description: "Monthly fuel usage analysis across all vehicles", icon: Fuel, color: "blue", type: "fuel_consumption", statsEndpoint: () => fuelAPI.getStats() },
  { id: "driver", title: "Driver Performance", description: "Driver ratings, safety scores, and trip metrics", icon: Users, color: "green", type: "driver_performance", statsEndpoint: () => driversAPI.getStats() },
  { id: "maintenance", title: "Maintenance Costs", description: "Maintenance expenses and forecast analysis", icon: Wrench, color: "orange", type: "maintenance_costs" },
  { id: "vehicle", title: "Vehicle Utilization", description: "Vehicle usage statistics and efficiency metrics", icon: Car, color: "purple", type: "vehicle_utilization", statsEndpoint: () => vehiclesAPI.getStats() },
  { id: "summary", title: "Monthly Summary", description: "Comprehensive monthly fleet performance report", icon: BarChart3, color: "slate", type: "monthly_summary", statsEndpoint: () => tripsAPI.getStats() },
  { id: "cpk", title: "Cost Per Kilometer", description: "Operating cost analysis per kilometer driven", icon: TrendingUp, color: "red", type: "cost_per_kilometer", statsEndpoint: () => expensesAPI.getStats() },
];

const REPORT_TYPES = BUILTIN_REPORTS.map((r) => ({ value: r.type, label: r.title }));

const COLOR_CONFIG: Record<string, string> = {
  blue: "bg-blue-50 text-blue-600",
  green: "bg-emerald-50 text-emerald-600",
  orange: "bg-amber-50 text-amber-600",
  purple: "bg-purple-50 text-purple-600",
  slate: "bg-slate-100 text-slate-500",
  red: "bg-red-50 text-red-600",
};

function objectToCSV(data: Record<string, any>[]): string {
  if (data.length === 0) return "";
  const headers = Object.keys(data[0]);
  const rows = data.map((row) =>
    headers.map((h) => {
      const val = row[h];
      const str = val === null || val === undefined ? "" : String(val);
      return str.includes(",") || str.includes('"') || str.includes("\n")
        ? `"${str.replace(/"/g, '""')}"`
        : str;
    }).join(",")
  );
  return [headers.join(","), ...rows].join("\n");
}

function downloadCSV(csv: string, filename: string) {
  const blob = new Blob([csv], { type: "text/csv;charset=utf-8;" });
  const url = URL.createObjectURL(blob);
  const a = document.createElement("a");
  a.href = url;
  a.download = filename;
  a.click();
  URL.revokeObjectURL(url);
}

export default function ReportsPage() {
  const { toast } = useToast();
  const [reports] = useState<ReportDef[]>(BUILTIN_REPORTS);
  const [generatedReports, setGeneratedReports] = useState<GeneratedReport[]>([]);
  const [loading, setLoading] = useState(true);
  const [generating, setGenerating] = useState<string | null>(null);
  const [successId, setSuccessId] = useState<string | null>(null);

  const [customModalOpen, setCustomModalOpen] = useState(false);
  const [customType, setCustomType] = useState(BUILTIN_REPORTS[0].type);
  const [customDateFrom, setCustomDateFrom] = useState("");
  const [customDateTo, setCustomDateTo] = useState("");
  const [customLoading, setCustomLoading] = useState(false);
  const [customData, setCustomData] = useState<any[] | null>(null);

  useEffect(() => { fetchReports(); }, []);

  async function fetchReports() {
    try {
      setLoading(true);
      const res = await aiAPI.listReports();
      const items: GeneratedReport[] = res.data.results || [];
      setGeneratedReports(items);
    } catch {
      toast("error", "Failed to load reports");
    } finally {
      setLoading(false);
    }
  }

  function getLastGenerated(type: string): string | null {
    const match = generatedReports.find((r) => r.report_type === type);
    if (!match) return null;
    return new Date(match.generated_at).toLocaleDateString();
  }

  async function handleGenerate(report: ReportDef) {
    try {
      setGenerating(report.id);
      const now = new Date();
      const dateFrom = new Date(now.getFullYear(), now.getMonth(), 1).toISOString().split("T")[0];
      const dateTo = now.toISOString().split("T")[0];
      await api.post("/ai/reports/", {
        report_type: report.type,
        title: report.title,
        date_from: dateFrom,
        date_to: dateTo,
      });
      setSuccessId(report.id);
      setTimeout(() => setSuccessId(null), 3000);
      await fetchReports();
      toast("success", `${report.title} report generated`);
    } catch {
      toast("error", `Failed to generate ${report.title} report`);
    } finally {
      setGenerating(null);
    }
  }

  function handleDownload(report: ReportDef) {
    const latest = generatedReports.find((r) => r.report_type === report.type);
    if (!latest) return;

    let dataRows: Record<string, any>[] = [];
    if (latest.data && typeof latest.data === "object") {
      if (Array.isArray(latest.data)) {
        dataRows = latest.data;
      } else if (latest.data.results && Array.isArray(latest.data.results)) {
        dataRows = latest.data.results;
      } else {
        dataRows = [latest.data];
      }
    }

    if (dataRows.length === 0) {
      dataRows = [{ report_type: latest.report_type, title: latest.title, generated_at: latest.generated_at }];
    }

    const flatRows = dataRows.map((row) => {
      const flat: Record<string, any> = {};
      for (const [key, val] of Object.entries(row)) {
        if (val !== null && typeof val === "object") {
          flat[key] = JSON.stringify(val);
        } else {
          flat[key] = val;
        }
      }
      return flat;
    });

    const csv = objectToCSV(flatRows);
    const filename = `${report.title.toLowerCase().replace(/\s+/g, "-")}-${latest.id}.csv`;
    downloadCSV(csv, filename);
  }

  async function handleCustomReport() {
    setCustomLoading(true);
    setCustomData(null);
    try {
      const reportDef = BUILTIN_REPORTS.find((r) => r.type === customType);
      let data: any = null;

      if (reportDef?.statsEndpoint) {
        const res = await reportDef.statsEndpoint();
        data = res.data;
      } else {
        const res = await api.post("/ai/reports/", {
          report_type: customType,
          title: reportDef?.title || customType,
          date_from: customDateFrom || undefined,
          date_to: customDateTo || undefined,
        });
        data = res.data;
      }

      if (data && typeof data === "object") {
        const rows = Array.isArray(data) ? data : data.results ? data.results : [data];
        setCustomData(rows);
        toast("success", "Report data loaded");
      }
    } catch {
      toast("error", "Failed to generate custom report");
    } finally {
      setCustomLoading(false);
    }
  }

  function handleDownloadCustomCSV() {
    if (!customData || customData.length === 0) return;
    const flatRows = customData.map((row) => {
      const flat: Record<string, any> = {};
      for (const [key, val] of Object.entries(row)) {
        if (val !== null && typeof val === "object") {
          flat[key] = JSON.stringify(val);
        } else {
          flat[key] = val;
        }
      }
      return flat;
    });
    const csv = objectToCSV(flatRows);
    const label = BUILTIN_REPORTS.find((r) => r.type === customType)?.title || customType;
    downloadCSV(csv, `${label.toLowerCase().replace(/\s+/g, "-")}-custom.csv`);
  }

  if (loading) {
    return (
      <div className="flex items-center justify-center min-h-[60vh]">
        <Loader2 className="w-8 h-8 text-blue-600 animate-spin" />
      </div>
    );
  }

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Reports</h1>
          <p className="text-sm text-slate-500 mt-1">Generate and download fleet reports</p>
        </div>
        <button
          onClick={() => { setCustomModalOpen(true); setCustomData(null); }}
          className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white rounded-xl hover:bg-blue-700 text-sm font-semibold shadow-sm transition-colors"
        >
          <Calendar className="w-4 h-4" /> Custom Report
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-5">
        {reports.map((report) => {
          const lastGen = getLastGenerated(report.type);
          const isGenerating = generating === report.id;
          const isSuccess = successId === report.id;
          return (
            <div key={report.id} className="bg-white rounded-2xl border border-slate-100 p-6 shadow-sm hover:shadow-md transition-all cursor-pointer group">
              <div className="flex items-start justify-between mb-4">
                <div className={`p-3 rounded-xl ${COLOR_CONFIG[report.color]}`}>
                  <report.icon className="w-6 h-6" />
                </div>
                <button
                  onClick={() => handleDownload(report)}
                  className="p-2 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors opacity-0 group-hover:opacity-100"
                  disabled={!lastGen}
                >
                  <Download className="w-4 h-4" />
                </button>
              </div>
              <h3 className="font-semibold text-slate-900 mb-1">{report.title}</h3>
              <p className="text-sm text-slate-500 mb-4 leading-relaxed">{report.description}</p>
              <div className="flex items-center justify-between pt-4 border-t border-slate-100">
                <span className="text-xs text-slate-400">
                  {lastGen ? `Last: ${lastGen}` : "Not yet generated"}
                </span>
                {isSuccess ? (
                  <span className="flex items-center gap-1 text-xs font-semibold text-emerald-600">
                    <CheckCircle2 className="w-3.5 h-3.5" /> Done
                  </span>
                ) : (
                  <button
                    onClick={() => handleGenerate(report)}
                    disabled={isGenerating}
                    className="text-xs font-semibold text-blue-600 hover:text-blue-700 disabled:opacity-50"
                  >
                    {isGenerating ? (
                      <span className="flex items-center gap-1">
                        <Loader2 className="w-3 h-3 animate-spin" /> Generating…
                      </span>
                    ) : (
                      "Generate →"
                    )}
                  </button>
                )}
              </div>
            </div>
          );
        })}
      </div>

      <Modal isOpen={customModalOpen} onClose={() => setCustomModalOpen(false)} title="Custom Report" size="lg">
        <div className="space-y-4">
          <FormField label="Report Type" required>
            <FormSelect value={customType} onChange={(e) => setCustomType(e.target.value)}>
              {REPORT_TYPES.map((rt) => (
                <option key={rt.value} value={rt.value}>{rt.label}</option>
              ))}
            </FormSelect>
          </FormField>

          <div className="grid grid-cols-2 gap-4">
            <FormField label="Date From">
              <FormInput type="date" value={customDateFrom} onChange={(e) => setCustomDateFrom(e.target.value)} />
            </FormField>
            <FormField label="Date To">
              <FormInput type="date" value={customDateTo} onChange={(e) => setCustomDateTo(e.target.value)} />
            </FormField>
          </div>

          <div className="flex justify-end gap-3 pt-2">
            <button
              onClick={() => setCustomModalOpen(false)}
              className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors"
            >
              Cancel
            </button>
            <button
              onClick={handleCustomReport}
              disabled={customLoading}
              className="flex items-center gap-2 px-5 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50"
            >
              {customLoading ? <Loader2 className="w-4 h-4 animate-spin" /> : null}
              {customLoading ? "Generating…" : "Generate"}
            </button>
          </div>

          {customData && (
            <div className="mt-4 border border-slate-100 rounded-xl overflow-hidden">
              <div className="flex items-center justify-between px-4 py-3 bg-slate-50 border-b border-slate-100">
                <span className="text-sm font-medium text-slate-700">
                  {customData.length} row{customData.length !== 1 && "s"}
                </span>
                <button
                  onClick={handleDownloadCustomCSV}
                  className="flex items-center gap-1.5 text-xs font-medium text-blue-600 hover:text-blue-700"
                >
                  <Download className="w-3.5 h-3.5" /> Export CSV
                </button>
              </div>
              <div className="overflow-x-auto max-h-80 overflow-y-auto">
                <table className="w-full text-sm">
                  <thead>
                    <tr className="border-b border-slate-100">
                      {customData.length > 0 &&
                        Object.keys(customData[0])
                          .filter((k) => typeof customData[0][k] !== "object" || customData[0][k] === null)
                          .map((key) => (
                            <th key={key} className="px-4 py-2.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider whitespace-nowrap">
                              {key.replace(/_/g, " ")}
                            </th>
                          ))}
                    </tr>
                  </thead>
                  <tbody>
                    {customData.map((row, i) => (
                      <tr key={i} className="border-b border-slate-50 last:border-0 hover:bg-slate-50/50">
                        {Object.keys(row)
                          .filter((k) => typeof row[k] !== "object" || row[k] === null)
                          .map((key) => (
                            <td key={key} className="px-4 py-2.5 text-slate-700 whitespace-nowrap">
                              {row[key] !== null && row[key] !== undefined ? String(row[key]) : "—"}
                            </td>
                          ))}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </div>
      </Modal>
    </div>
  );
}
