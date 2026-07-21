"use client";

import { useState, useEffect, useCallback } from "react";
import {
  Users,
  Search,
  Plus,
  Loader2,
  Mail,
  Phone,
  Shield,
  Edit,
  Trash2,
  Eye,
  AlertCircle,
  RefreshCw,
  UserCheck,
  Crown,
  Truck,
} from "lucide-react";
import { usersAPI } from "@/lib/api";
import { Modal, FormField, FormInput, FormSelect, ConfirmDialog } from "@/components/ui/modal";
import { useToast } from "@/components/ui/toast";

interface User {
  id: string;
  username: string;
  email: string;
  first_name: string;
  last_name: string;
  full_name: string;
  role: "super_admin" | "company_admin" | "manager" | "driver" | "viewer";
  phone_number: string;
  is_active: boolean;
  company: number | null;
  created_at: string;
}

const ROLE_CONFIG: Record<string, { label: string; color: string; bgColor: string; icon: any }> = {
  super_admin: { label: "Super Admin", color: "text-blue-700", bgColor: "bg-blue-50", icon: Crown },
  company_admin: { label: "Admin", color: "text-blue-700", bgColor: "bg-blue-50", icon: Shield },
  manager: { label: "Manager", color: "text-purple-700", bgColor: "bg-purple-50", icon: Users },
  driver: { label: "Driver", color: "text-emerald-700", bgColor: "bg-emerald-50", icon: Truck },
  viewer: { label: "Viewer", color: "text-slate-600", bgColor: "bg-slate-100", icon: Eye },
};

const AVATAR_GRADIENTS: Record<string, string> = {
  super_admin: "from-blue-500 to-blue-600",
  company_admin: "from-blue-500 to-blue-600",
  manager: "from-purple-500 to-purple-600",
  driver: "from-emerald-500 to-emerald-600",
  viewer: "from-slate-400 to-slate-500",
};

type RoleFilter = "all" | "admin" | "manager" | "driver" | "viewer";

const emptyForm = {
  username: "",
  email: "",
  password: "",
  first_name: "",
  last_name: "",
  phone_number: "",
  role: "driver",
};

export default function TeamPage() {
  const { toast } = useToast();
  const [users, setUsers] = useState<User[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [totalCount, setTotalCount] = useState(0);
  const [search, setSearch] = useState("");
  const [debouncedSearch, setDebouncedSearch] = useState("");
  const [roleFilter, setRoleFilter] = useState<RoleFilter>("all");

  // Modals
  const [showCreate, setShowCreate] = useState(false);
  const [showEdit, setShowEdit] = useState(false);
  const [showView, setShowView] = useState(false);
  const [showDelete, setShowDelete] = useState(false);
  const [selectedUser, setSelectedUser] = useState<User | null>(null);

  // Form
  const [form, setForm] = useState(emptyForm);
  const [submitting, setSubmitting] = useState(false);

  // Search debounce
  useEffect(() => {
    const t = setTimeout(() => setDebouncedSearch(search), 300);
    return () => clearTimeout(t);
  }, [search]);

  const fetchUsers = useCallback(async () => {
    try {
      setLoading(true);
      setError(null);
      const params: any = {};
      if (roleFilter === "admin") {
        params.role = "company_admin";
      } else if (roleFilter !== "all") {
        params.role = roleFilter;
      }
      if (debouncedSearch) params.search = debouncedSearch;
      const res = await usersAPI.list(params);
      let results = res.data.results || [];
      if (roleFilter === "admin") {
        results = results.filter((u: User) => u.role === "super_admin" || u.role === "company_admin");
      }
      setUsers(results);
      setTotalCount(res.data.count || 0);
    } catch (err: any) {
      setError(err?.response?.data?.detail || err?.message || "Failed to load team members");
    } finally {
      setLoading(false);
    }
  }, [roleFilter, debouncedSearch]);

  useEffect(() => { fetchUsers(); }, [fetchUsers]);

  const handleChange = (e: React.ChangeEvent<HTMLInputElement | HTMLSelectElement>) => {
    setForm({ ...form, [e.target.name]: e.target.value });
  };

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      setSubmitting(true);
      await usersAPI.create(form);
      toast("success", "Member invited successfully");
      setShowCreate(false);
      setForm(emptyForm);
      fetchUsers();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to invite member");
    } finally {
      setSubmitting(false);
    }
  };

  const handleEdit = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!selectedUser) return;
    try {
      setSubmitting(true);
      const payload: any = { ...form };
      delete payload.password;
      await usersAPI.update(selectedUser.id, payload);
      toast("success", "Member updated successfully");
      setShowEdit(false);
      setSelectedUser(null);
      setForm(emptyForm);
      fetchUsers();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to update member");
    } finally {
      setSubmitting(false);
    }
  };

  const handleDelete = async () => {
    if (!selectedUser) return;
    try {
      setSubmitting(true);
      await usersAPI.delete(selectedUser.id);
      toast("success", "Member deleted successfully");
      setShowDelete(false);
      setSelectedUser(null);
      fetchUsers();
    } catch (err: any) {
      toast("error", err?.response?.data?.detail || "Failed to delete member");
    } finally {
      setSubmitting(false);
    }
  };

  const openCreate = () => {
    setForm(emptyForm);
    setShowCreate(true);
  };

  const openEdit = (user: User) => {
    setSelectedUser(user);
    setForm({
      username: user.username,
      email: user.email,
      password: "",
      first_name: user.first_name,
      last_name: user.last_name,
      phone_number: user.phone_number || "",
      role: user.role === "super_admin" ? "company_admin" : user.role,
    });
    setShowEdit(true);
  };

  const openView = (user: User) => {
    setSelectedUser(user);
    setShowView(true);
  };

  const openDelete = (user: User) => {
    setSelectedUser(user);
    setShowDelete(true);
  };

  const roleCounts = {
    all: users.length,
    admins: users.filter((u) => u.role === "super_admin" || u.role === "company_admin").length,
    managers: users.filter((u) => u.role === "manager").length,
    drivers: users.filter((u) => u.role === "driver").length,
    viewers: users.filter((u) => u.role === "viewer").length,
  };

  const activeCount = users.filter((u) => u.is_active).length;
  const adminCount = users.filter((u) => u.role === "super_admin" || u.role === "company_admin").length;

  const roleTabs: { key: RoleFilter; label: string; count: number }[] = [
    { key: "all", label: "All", count: roleCounts.all },
    { key: "admin", label: "Admins", count: roleCounts.admins },
    { key: "manager", label: "Managers", count: roleCounts.managers },
    { key: "driver", label: "Drivers", count: roleCounts.drivers },
    { key: "viewer", label: "Viewers", count: roleCounts.viewers },
  ];

  const detailRow = (label: string, value?: string | number | null) => (
    <div className="flex justify-between py-2 border-b border-slate-50 last:border-0">
      <span className="text-sm text-slate-500">{label}</span>
      <span className="text-sm font-medium text-slate-800">{value || "—"}</span>
    </div>
  );

  const createUserForm = (isEdit: boolean) => (
    <form onSubmit={isEdit ? handleEdit : handleCreate} className="space-y-4">
      <FormField label="Username" required>
        <FormInput name="username" value={form.username} onChange={handleChange} placeholder="Username" required />
      </FormField>
      <FormField label="Email" required>
        <FormInput type="email" name="email" value={form.email} onChange={handleChange} placeholder="Email" required />
      </FormField>
      {!isEdit && (
        <FormField label="Password" required>
          <FormInput type="password" name="password" value={form.password} onChange={handleChange} placeholder="Password" required />
        </FormField>
      )}
      <div className="grid grid-cols-2 gap-4">
        <FormField label="First Name" required>
          <FormInput name="first_name" value={form.first_name} onChange={handleChange} placeholder="First name" required />
        </FormField>
        <FormField label="Last Name" required>
          <FormInput name="last_name" value={form.last_name} onChange={handleChange} placeholder="Last name" required />
        </FormField>
      </div>
      <div className="grid grid-cols-2 gap-4">
        <FormField label="Phone">
          <FormInput name="phone_number" value={form.phone_number} onChange={handleChange} placeholder="Phone number" />
        </FormField>
        <FormField label="Role" required>
          <FormSelect name="role" value={form.role} onChange={handleChange} required>
            <option value="company_admin">Admin</option>
            <option value="manager">Manager</option>
            <option value="driver">Driver</option>
            <option value="viewer">Viewer</option>
          </FormSelect>
        </FormField>
      </div>
      <div className="flex justify-end gap-3 pt-2">
        <button
          type="button"
          onClick={() => { isEdit ? (setShowEdit(false), setSelectedUser(null)) : setShowCreate(false); setForm(emptyForm); }}
          className="px-4 py-2.5 text-sm font-medium text-slate-600 bg-slate-100 hover:bg-slate-200 rounded-xl transition-colors"
        >
          Cancel
        </button>
        <button
          type="submit"
          disabled={submitting}
          className="px-4 py-2.5 text-sm font-semibold text-white bg-blue-600 hover:bg-blue-700 rounded-xl transition-colors disabled:opacity-50"
        >
          {submitting ? <Loader2 className="w-4 h-4 animate-spin inline" /> : isEdit ? "Save Changes" : "Invite Member"}
        </button>
      </div>
    </form>
  );

  return (
    <div className="space-y-6 animate-fade-in">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Team Members</h1>
          <p className="text-sm text-slate-500 mt-1">{totalCount} members in your organization</p>
        </div>
        <button
          onClick={openCreate}
          className="flex items-center gap-2 px-5 py-2.5 bg-blue-600 text-white rounded-xl hover:bg-blue-700 text-sm font-semibold shadow-sm transition-colors"
        >
          <Plus className="w-4 h-4" /> Invite Member
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
        <StatBox icon={Users} label="Total Members" value={totalCount} color="blue" />
        <StatBox icon={UserCheck} label="Active" value={activeCount} color="green" />
        <StatBox icon={Shield} label="Admins" value={adminCount} color="purple" />
      </div>

      {error && (
        <div className="bg-red-50 border border-red-200 rounded-2xl p-4 flex items-center gap-3">
          <AlertCircle className="w-5 h-5 text-red-500 flex-shrink-0" />
          <p className="text-sm text-red-700 flex-1">{error}</p>
          <button
            onClick={fetchUsers}
            className="flex items-center gap-1.5 px-3 py-1.5 text-xs font-semibold text-red-700 hover:bg-red-100 rounded-lg transition-colors"
          >
            <RefreshCw className="w-3.5 h-3.5" />
            Retry
          </button>
        </div>
      )}

      <div className="bg-white rounded-2xl border border-slate-100 p-4 shadow-sm space-y-4">
        <div className="flex gap-2 flex-wrap">
          {roleTabs.map((tab) => (
            <button
              key={tab.key}
              onClick={() => setRoleFilter(tab.key)}
              className={`px-4 py-2 rounded-xl text-sm font-medium transition-all ${
                roleFilter === tab.key
                  ? "bg-blue-600 text-white shadow-sm"
                  : "bg-slate-50 text-slate-600 border border-slate-200 hover:bg-slate-100"
              }`}
            >
              {tab.label}
              <span className={`ml-1.5 text-xs ${roleFilter === tab.key ? "text-blue-200" : "text-slate-400"}`}>
                ({tab.count})
              </span>
            </button>
          ))}
        </div>
        <div className="relative">
          <Search className="absolute left-3.5 top-1/2 -translate-y-1/2 w-[18px] h-[18px] text-slate-400" />
          <input
            type="text"
            placeholder="Search by name, email or username..."
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            className="w-full pl-11 pr-4 py-2.5 bg-slate-50 border border-slate-100 rounded-xl text-sm text-slate-700 placeholder-slate-400 focus:outline-none focus:ring-2 focus:ring-blue-500/20 focus:border-blue-500 focus:bg-white transition-all"
          />
        </div>
      </div>

      <div className="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
        {loading ? (
          <div className="flex flex-col items-center justify-center py-20">
            <Loader2 className="w-8 h-8 text-blue-500 animate-spin mb-3" />
            <p className="text-sm text-slate-500">Loading team members...</p>
          </div>
        ) : (
          <>
            <table className="w-full">
              <thead className="bg-slate-50/80">
                <tr>
                  <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Member</th>
                  <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Email</th>
                  <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Role</th>
                  <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Phone</th>
                  <th className="px-6 py-3.5 text-left text-xs font-semibold text-slate-500 uppercase tracking-wider">Status</th>
                  <th className="px-6 py-3.5 text-right text-xs font-semibold text-slate-500 uppercase tracking-wider">Actions</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-100">
                {users.map((user) => {
                  const roleConf = ROLE_CONFIG[user.role] || ROLE_CONFIG.viewer;
                  const initials = `${user.first_name?.[0] || ""}${user.last_name?.[0] || ""}`.toUpperCase();
                  const gradient = AVATAR_GRADIENTS[user.role] || "from-slate-400 to-slate-500";

                  return (
                    <tr key={user.id} className="hover:bg-slate-50/50 transition-colors">
                      <td className="px-6 py-4">
                        <div className="flex items-center gap-3">
                          <div className={`w-10 h-10 bg-gradient-to-br ${gradient} rounded-xl flex items-center justify-center shadow-sm`}>
                            <span className="text-white text-sm font-semibold">{initials}</span>
                          </div>
                          <div>
                            <p className="font-semibold text-slate-800">{user.full_name || `${user.first_name} ${user.last_name}`}</p>
                            <p className="text-xs text-slate-400">@{user.username}</p>
                          </div>
                        </div>
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex items-center gap-1.5">
                          <Mail className="w-3.5 h-3.5 text-slate-400" />
                          <span className="text-sm text-slate-600">{user.email}</span>
                        </div>
                      </td>
                      <td className="px-6 py-4">
                        <span className={`inline-flex items-center gap-1.5 px-2.5 py-1 text-xs font-semibold rounded-lg ${roleConf.bgColor} ${roleConf.color}`}>
                          <roleConf.icon className="w-3.5 h-3.5" />
                          {roleConf.label}
                        </span>
                      </td>
                      <td className="px-6 py-4">
                        <div className="flex items-center gap-1.5">
                          <Phone className="w-3.5 h-3.5 text-slate-400" />
                          <span className="text-sm text-slate-600">{user.phone_number || "—"}</span>
                        </div>
                      </td>
                      <td className="px-6 py-4">
                        <span className={`inline-flex items-center px-2.5 py-1 text-xs font-semibold rounded-lg ${user.is_active ? "bg-emerald-50 text-emerald-700" : "bg-slate-100 text-slate-500"}`}>
                          {user.is_active ? "Active" : "Inactive"}
                        </span>
                      </td>
                      <td className="px-6 py-4 text-right">
                        <div className="flex items-center justify-end gap-1">
                          <button onClick={() => openView(user)} className="p-2 text-slate-400 hover:text-blue-600 hover:bg-blue-50 rounded-lg transition-colors">
                            <Eye className="w-4 h-4" />
                          </button>
                          <button onClick={() => openEdit(user)} className="p-2 text-slate-400 hover:text-emerald-600 hover:bg-emerald-50 rounded-lg transition-colors">
                            <Edit className="w-4 h-4" />
                          </button>
                          <button onClick={() => openDelete(user)} className="p-2 text-slate-400 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors">
                            <Trash2 className="w-4 h-4" />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
            {users.length === 0 && (
              <div className="text-center py-12">
                <Users className="w-12 h-12 text-slate-300 mx-auto mb-3" />
                <p className="text-sm text-slate-500">No team members found matching your criteria.</p>
              </div>
            )}
          </>
        )}
      </div>

      {/* Create Modal */}
      <Modal isOpen={showCreate} onClose={() => setShowCreate(false)} title="Invite Member">
        {createUserForm(false)}
      </Modal>

      {/* Edit Modal */}
      <Modal isOpen={showEdit} onClose={() => { setShowEdit(false); setSelectedUser(null); setForm(emptyForm); }} title="Edit Member">
        {createUserForm(true)}
      </Modal>

      {/* View Modal */}
      <Modal isOpen={showView} onClose={() => { setShowView(false); setSelectedUser(null); }} title="Member Details">
        {selectedUser && (
          <div className="space-y-1">
            {detailRow("Full Name", selectedUser.full_name || `${selectedUser.first_name} ${selectedUser.last_name}`)}
            {detailRow("Username", selectedUser.username)}
            {detailRow("Email", selectedUser.email)}
            {detailRow("Role", ROLE_CONFIG[selectedUser.role]?.label || selectedUser.role)}
            {detailRow("Phone", selectedUser.phone_number)}
            {detailRow("Status", selectedUser.is_active ? "Active" : "Inactive")}
          </div>
        )}
      </Modal>

      {/* Delete Confirm */}
      <ConfirmDialog
        isOpen={showDelete}
        onClose={() => { setShowDelete(false); setSelectedUser(null); }}
        onConfirm={handleDelete}
        title="Delete Member"
        message={`Are you sure you want to delete ${selectedUser?.full_name || selectedUser?.username || "this member"}? This action cannot be undone.`}
        confirmText="Delete"
        loading={submitting}
      />
    </div>
  );
}

function StatBox({ icon: Icon, label, value, color }: { icon: any; label: string; value: number; color: string }) {
  const colors: Record<string, string> = {
    blue: "bg-blue-50 text-blue-600",
    green: "bg-emerald-50 text-emerald-600",
    purple: "bg-purple-50 text-purple-600",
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
}
