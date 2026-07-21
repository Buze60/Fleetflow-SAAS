"use client";

import { useState, useEffect, useCallback } from "react";
import { DollarSign, Search, Plus, Loader2, AlertCircle, TrendingUp, BarChart3, Eye, Pencil, Trash2 } from "lucide-react";
import { expensesAPI, vehiclesAPI } from "@/lib/api";
import { Modal, FormField, FormInput, FormSelect, FormTextarea, ConfirmDialog } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface Expense {
  id: string;
  expense_number: string;
  title: string;
  description: string;
  amount: number;
  currency: string;
  payment_method: string;
  category: { id: string; name: string } | null;
  vehicle: { id: string; plate_number: string } | null;
  driver: { first_name: string; last_name: string } | null;
  trip: any | null;
  is_approved: boolean;
  expense_date: string;
  notes: string;
  created_at: string;
}

interface ExpenseStats {
  total_amount: number;
  category_breakdown: { category: string; total: number }[];
  monthly_trend: { month: string; total: number }[];
  [key: string]: any;
}

interface ExpenseCategory {
  id: string;
  name: string;
  description: string;
  is_active: boolean;
}

interface Vehicle {
  id: string;
  plate_number: string;
}

const emptyForm = {
  title: "",
  description: "",
  amount: "",
  currency: "ETB",
  payment_method: "cash",
  category: "",
  vehicle: "",
  expense_date: "",
  notes: "",
};

export default function ExpensesPage() {
  const { toast } = useToast();
  const [expenses, setExpenses] = useState<Expense[]>([]);
  const [stats, setStats] = useState<ExpenseStats | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [statusFilter, setStatusFilter] = useState("all");
  const [searchQuery, setSearchQuery] = useState("");
  const [actionLoading, setActionLoading] = useState<string | null>(null);

  const [categories, setCategories] = useState<ExpenseCategory[]>([]);
  const [vehicles, setVehicles] = useState<Vehicle[]>([]);

  const [showCreateModal, setShowCreateModal] = useState(false);
  const [showDetailModal, setShowDetailModal] = useState(false);
  const [showEditModal, setShowEditModal] = useState(false);
  const [showDeleteDialog, setShowDeleteDialog] = useState(false);
  const [selectedExpense, setSelectedExpense] = useState<Expense | null>(null);

  const [createForm, setCreateForm] = useState(emptyForm);
  const [editForm, setEditForm] = useState(emptyForm);
  const [formLoading, setFormLoading] = useState(false);
  const [formErrors, setFormErrors] = useState<Record<string, string>>({});

  const fetchData = useCallback(async () => {
    setLoading(true);
    setError(null);
    try {
      const params: any = {};
      if (statusFilter !== "all") params.status = statusFilter;
      if (searchQuery) params.search = searchQuery;

      const [expensesRes, statsRes] = await Promise.allSettled([
        expensesAPI.list(params),
        expensesAPI.getStats(),
      ]);

      if (expensesRes.status === "fulfilled") {
        const data = expensesRes.value.data;
        setExpenses(data.results ?? data);
      } else {
        throw new Error("Failed to load expenses");
      }

      if (statsRes.status === "fulfilled") {
        setStats(statsRes.value.data);
      }
    } catch (err: any) {
      setError(err?.response?.data?.detail || err.message || "Something went wrong");
    } finally {
      setLoading(false);
    }
  }, [statusFilter, searchQuery]);

  useEffect(() => {
    fetchData();
  }, [fetchData]);

  useEffect(() => {
    expensesAPI.listCategories().then((r) => setCategories(r.data.results ?? r.data)).catch(() => {});
    vehiclesAPI.list().then((r) => setVehicles(r.data.results ?? r.data)).catch(() => {});
  }, []);

  const validateForm = (form: typeof emptyForm): boolean => {
    const errors: Record<string, string> = {};
    if (!form.title.trim()) errors.title = "Title is required";
    if (!form.amount || Number(form.amount) <= 0) errors.amount = "Valid amount is required";
    if (!form.expense_date) errors.expense_date = "Date is required";
    setFormErrors(errors);
    return Object.keys(errors).length === 0;
  };

  const handleCreate = async () => {
    if (!validateForm(createForm)) return;
    setFormLoading(true);
    try {
      await expensesAPI.create({
        title: createForm.title,
        description: createForm.description,
        amount: Number(createForm.amount),
        currency: createForm.currency,
        payment_method: createForm.payment_method,
        category: createForm.category || null,
        vehicle: createForm.vehicle || null,
        expense_date: createForm.expense_date,
        notes: createForm.notes,
      });
      toast("success", "Expense created successfully");
      setShowCreateModal(false);
      setCreateForm(emptyForm);
      setFormErrors({});
      await fetchData();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to create expense");
    } finally {
      setFormLoading(false);
    }
  };

  const handleEdit = async () => {
    if (!selectedExpense || !validateForm(editForm)) return;
    setFormLoading(true);
    try {
      await expensesAPI.update(selectedExpense.id, {
        title: editForm.title,
        description: editForm.description,
        amount: Number(editForm.amount),
        currency: editForm.currency,
        payment_method: editForm.payment_method,
        category: editForm.category || null,
        vehicle: editForm.vehicle || null,
        expense_date: editForm.expense_date,
        notes: editForm.notes,
      });
      toast("success", "Expense updated successfully");
      setShowEditModal(false);
      setSelectedExpense(null);
      setFormErrors({});
      await fetchData();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to update expense");
    } finally {
      setFormLoading(false);
    }
  };

  const handleDelete = async () => {
    if (!selectedExpense) return;
    setActionLoading(selectedExpense.id);
    try {
      await expensesAPI.delete(selectedExpense.id);
      toast("success", "Expense deleted successfully");
      setShowDeleteDialog(false);
      setSelectedExpense(null);
      await fetchData();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to delete expense");
    } finally {
      setActionLoading(null);
    }
  };

  const openDetail = (expense: Expense) => {
    setSelectedExpense(expense);
    setShowDetailModal(true);
  };

  const openEdit = (expense: Expense) => {
    setSelectedExpense(expense);
    setEditForm({
      title: expense.title,
      description: expense.description || "",
      amount: String(expense.amount),
      currency: expense.currency || "ETB",
      payment_method: expense.payment_method || "cash",
      category: expense.category?.id || "",
      vehicle: expense.vehicle?.id || "",
      expense_date: expense.expense_date || "",
      notes: expense.notes || "",
    });
    setFormErrors({});
    setShowEditModal(true);
  };

  const openDelete = (expense: Expense) => {
    setSelectedExpense(expense);
    setShowDeleteDialog(true);
  };

  const driverName = (e: Expense) =>
    e.driver ? `${e.driver.first_name} ${e.driver.last_name}` : "\u2014";

  const vehiclePlate = (e: Expense) => e.vehicle?.plate_number ?? "\u2014";

  const formatCurrency = (amount: number) =>
    amount.toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });

  const statusStyles: Record<string, string> = {
    pending: "bg-amber-50 text-amber-700",
    approved: "bg-emerald-50 text-emerald-700",
    rejected: "bg-red-50 text-red-700",
  };

  const paymentMethodLabel: Record<string, string> = {
    cash: "Cash",
    card: "Card",
    mobile: "Mobile",
    bank_transfer: "Bank Transfer",
    credit: "Credit",
  };

  const ExpenseForm = ({ form, setForm, isEdit }: { form: typeof emptyForm; setForm: (f: typeof emptyForm) => void; isEdit?: boolean }) => (
    <div className="space-y-4">
      <FormField label="Title" required error={formErrors.title}>
        <FormInput placeholder="Expense title" value={form.title} onChange={(e) => setForm({ ...form, title: e.target.value })} />
      </FormField>
      <FormField label="Description">
        <FormTextarea rows={3} placeholder="Description" value={form.description} onChange={(e) => setForm({ ...form, description: e.target.value })} />
      </FormField>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Amount" required error={formErrors.amount}>
          <FormInput type="number" step="0.01" placeholder="0.00" value={form.amount} onChange={(e) => setForm({ ...form, amount: e.target.value })} />
        </FormField>
        <FormField label="Currency">
          <FormSelect value={form.currency} onChange={(e) => setForm({ ...form, currency: e.target.value })}>
            <option value="ETB">ETB</option>
            <option value="USD">USD</option>
            <option value="EUR">EUR</option>
          </FormSelect>
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Payment Method">
          <FormSelect value={form.payment_method} onChange={(e) => setForm({ ...form, payment_method: e.target.value })}>
            {Object.entries(paymentMethodLabel).map(([val, label]) => (
              <option key={val} value={val}>{label}</option>
            ))}
          </FormSelect>
        </FormField>
        <FormField label="Category">
          <FormSelect value={form.category} onChange={(e) => setForm({ ...form, category: e.target.value })}>
            <option value="">Select category</option>
            {categories.map((c) => (
              <option key={c.id} value={c.id}>{c.name}</option>
            ))}
          </FormSelect>
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Vehicle">
          <FormSelect value={form.vehicle} onChange={(e) => setForm({ ...form, vehicle: e.target.value })}>
            <option value="">Select vehicle</option>
            {vehicles.map((v) => (
              <option key={v.id} value={v.id}>{v.plate_number}</option>
            ))}
          </FormSelect>
        </FormField>
        <FormField label="Date" required error={formErrors.expense_date}>
          <FormInput type="date" value={form.expense_date} onChange={(e) => setForm({ ...form, expense_date: e.target.value })} />
        </FormField>
      </div>
      <FormField label="Notes">
        <FormTextarea rows={2} placeholder="Additional notes" value={form.notes} onChange={(e) => setForm({ ...form, notes: e.target.value })} />
      </FormField>
    </div>
  );

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Expenses</h1>
          <p className="text-sm text-slate-500 mt-1">Track and manage fleet expenses</p>
        </div>
        <button onClick={() => { setCreateForm(emptyForm); setFormErrors({}); setShowCreateModal(true); }} className="flex items-center gap-2 px-4 py-2.5 bg-blue-600 text-white rounded-xl text-sm font-medium hover:bg-blue-700 transition-colors shadow-sm">
          <Plus className="w-4 h-4" />
          Add Expense
        </button>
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
            <div className="p-3 rounded-xl bg-blue-50"><DollarSign className="w-5 h-5 text-blue-600" /></div>
            <div><p className="text-xs text-slate-500">Total Expenses</p><p className="text-xl font-bold text-slate-900">{stats?.total_amount != null ? `${formatCurrency(stats.total_amount)} ETB` : "\u2014"}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-3 rounded-xl bg-amber-50"><TrendingUp className="w-5 h-5 text-amber-600" /></div>
            <div><p className="text-xs text-slate-500">This Month</p><p className="text-xl font-bold text-slate-900">{stats?.monthly_trend?.length ? `${formatCurrency(stats.monthly_trend[stats.monthly_trend.length - 1]?.total ?? 0)} ETB` : "\u2014"}</p></div>
          </div>
        </div>
        <div className="bg-white rounded-2xl border border-slate-100 p-5 shadow-sm">
          <div className="flex items-center gap-3">
            <div className="p-3 rounded-xl bg-emerald-50"><BarChart3 className="w-5 h-5 text-emerald-600" /></div>
            <div><p className="text-xs text-slate-500">Avg per Vehicle</p><p className="text-xl font-bold text-slate-900">{stats?.total_amount != null && expenses.length > 0 ? `${formatCurrency(stats.total_amount / Math.max(new Set(expenses.map(e => e.vehicle?.plate_number).filter(Boolean)).size, 1))} ETB` : "\u2014"}</p></div>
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
            placeholder="Search expenses..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-9 pr-4 py-2 rounded-xl border border-slate-200 text-sm text-slate-700 placeholder:text-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent bg-white w-64"
          />
        </div>
      </div>

      {loading ? (
        <div className="flex items-center justify-center py-20">
          <Loader2 className="w-6 h-6 text-blue-600 animate-spin" />
          <span className="ml-2 text-sm text-slate-500">Loading expenses...</span>
        </div>
      ) : (
        <div className="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
          <table className="w-full">
            <thead className="bg-slate-50/80">
              <tr>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Description</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Category</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Vehicle</th>
                <th className="px-6 py-3.5 text-right text-xs font-semibold text-slate-500 uppercase tracking-wider">Amount</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Date</th>
                <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Status</th>
                <th className="px-6 py-3.5 text-right text-xs font-semibold text-slate-500 uppercase tracking-wider">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100">
              {expenses.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-6 py-12 text-center text-sm text-slate-400">No expenses found</td>
                </tr>
              ) : (
                expenses.map((exp) => (
                  <tr key={exp.id} className="hover:bg-slate-50/50 transition-colors">
                    <td className="px-6 py-4">
                      <div>
                        <span className="text-sm font-medium text-slate-800">{exp.title}</span>
                        {exp.description && <p className="text-xs text-slate-400 mt-0.5 truncate max-w-[200px]">{exp.description}</p>}
                      </div>
                    </td>
                    <td className="px-6 py-4"><span className="text-sm text-slate-600">{exp.category?.name ?? "\u2014"}</span></td>
                    <td className="px-6 py-4"><span className="text-sm text-slate-600 font-mono">{vehiclePlate(exp)}</span></td>
                    <td className="px-6 py-4 text-right"><span className="text-sm font-semibold text-slate-800">{formatCurrency(exp.amount)} {exp.currency || "ETB"}</span></td>
                    <td className="px-6 py-4"><span className="text-sm text-slate-600">{exp.expense_date}</span></td>
                    <td className="px-6 py-4">
                      <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${exp.is_approved ? "bg-emerald-50 text-emerald-700" : "bg-amber-50 text-amber-700"}`}>
                        {exp.is_approved ? "Approved" : "Pending"}
                      </span>
                    </td>
                    <td className="px-6 py-4 text-right">
                      <div className="flex items-center justify-end gap-1.5">
                        <button onClick={() => openDetail(exp)} className="p-2 text-slate-500 bg-slate-50 hover:bg-slate-100 rounded-lg transition-colors">
                          <Eye className="w-4 h-4" />
                        </button>
                        <button onClick={() => openEdit(exp)} className="p-2 text-blue-600 bg-blue-50 hover:bg-blue-100 rounded-lg transition-colors">
                          <Pencil className="w-4 h-4" />
                        </button>
                        <button
                          onClick={() => openDelete(exp)}
                          disabled={actionLoading === exp.id}
                          className="p-2 text-red-600 bg-red-50 hover:bg-red-100 rounded-lg transition-colors disabled:opacity-50">
                          {actionLoading === exp.id ? <Loader2 className="w-4 h-4 animate-spin" /> : <Trash2 className="w-4 h-4" />}
                        </button>
                      </div>
                    </td>
                  </tr>
                ))
              )}
            </tbody>
          </table>
        </div>
      )}

      <Modal isOpen={showCreateModal} onClose={() => setShowCreateModal(false)} title="Add Expense" size="lg" loading={formLoading}>
        <ExpenseForm form={createForm} setForm={setCreateForm} />
        <div className="flex justify-end gap-3 mt-6 pt-4 border-t border-slate-100">
          <button onClick={() => setShowCreateModal(false)} className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors">Cancel</button>
          <button onClick={handleCreate} disabled={formLoading} className="px-4 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50">
            {formLoading ? <Loader2 className="w-4 h-4 animate-spin inline" /> : "Create Expense"}
          </button>
        </div>
      </Modal>

      <Modal isOpen={showEditModal} onClose={() => { setShowEditModal(false); setSelectedExpense(null); }} title="Edit Expense" size="lg" loading={formLoading}>
        <ExpenseForm form={editForm} setForm={setEditForm} isEdit />
        <div className="flex justify-end gap-3 mt-6 pt-4 border-t border-slate-100">
          <button onClick={() => { setShowEditModal(false); setSelectedExpense(null); }} className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors">Cancel</button>
          <button onClick={handleEdit} disabled={formLoading} className="px-4 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50">
            {formLoading ? <Loader2 className="w-4 h-4 animate-spin inline" /> : "Save Changes"}
          </button>
        </div>
      </Modal>

      <Modal isOpen={showDetailModal} onClose={() => { setShowDetailModal(false); setSelectedExpense(null); }} title="Expense Details" size="lg">
        {selectedExpense && (
          <div className="space-y-4">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm text-slate-500">Expense Number</p>
                <p className="text-sm font-semibold text-slate-800">{selectedExpense.expense_number}</p>
              </div>
              <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${selectedExpense.is_approved ? "bg-emerald-50 text-emerald-700" : "bg-amber-50 text-amber-700"}`}>
                {selectedExpense.is_approved ? "Approved" : "Pending"}
              </span>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Title</p><p className="text-sm font-medium text-slate-800">{selectedExpense.title}</p></div>
              <div><p className="text-xs text-slate-500">Amount</p><p className="text-sm font-semibold text-slate-800">{formatCurrency(selectedExpense.amount)} {selectedExpense.currency}</p></div>
            </div>
            {selectedExpense.description && <div><p className="text-xs text-slate-500">Description</p><p className="text-sm text-slate-700">{selectedExpense.description}</p></div>}
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Category</p><p className="text-sm text-slate-700">{selectedExpense.category?.name ?? "\u2014"}</p></div>
              <div><p className="text-xs text-slate-500">Payment Method</p><p className="text-sm text-slate-700">{paymentMethodLabel[selectedExpense.payment_method] || selectedExpense.payment_method}</p></div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Vehicle</p><p className="text-sm text-slate-700 font-mono">{vehiclePlate(selectedExpense)}</p></div>
              <div><p className="text-xs text-slate-500">Driver</p><p className="text-sm text-slate-700">{driverName(selectedExpense)}</p></div>
            </div>
            <div className="grid grid-cols-2 gap-4">
              <div><p className="text-xs text-slate-500">Date</p><p className="text-sm text-slate-700">{selectedExpense.expense_date}</p></div>
              <div><p className="text-xs text-slate-500">Created At</p><p className="text-sm text-slate-700">{new Date(selectedExpense.created_at).toLocaleString()}</p></div>
            </div>
            {selectedExpense.notes && <div><p className="text-xs text-slate-500">Notes</p><p className="text-sm text-slate-700">{selectedExpense.notes}</p></div>}
          </div>
        )}
      </Modal>

      <ConfirmDialog
        isOpen={showDeleteDialog}
        onClose={() => { setShowDeleteDialog(false); setSelectedExpense(null); }}
        onConfirm={handleDelete}
        title="Delete Expense"
        message={`Are you sure you want to delete "${selectedExpense?.title}"? This action cannot be undone.`}
        confirmText="Delete"
        loading={actionLoading === selectedExpense?.id}
      />
    </div>
  );
}
