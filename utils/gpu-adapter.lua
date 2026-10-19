local wezterm = require('wezterm')

---@alias WeztermGPUBackend 'Vulkan'|'Metal'|'Gl'|'Dx12'
---@alias WeztermGPUDeviceType 'DiscreteGpu'|'IntegratedGpu'|'Cpu'|'Other'

---@class WeztermGPUAdapter
---@field name string
---@field backend WeztermGPUBackend
---@field device number
---@field device_type WeztermGPUDeviceType
---@field driver? string
---@field driver_info? string
---@field vendor string

---@alias AdapterMap { [WeztermGPUBackend]: WeztermGPUAdapter|nil }|nil

---@class GpuAdapters
---@field __loaded boolean
---@field __count number adapters enumerated, once loaded
---@field DiscreteGpu AdapterMap
---@field IntegratedGpu AdapterMap
---@field Cpu AdapterMap
---@field Other AdapterMap
local GpuAdapters = {}
GpuAdapters.__index = GpuAdapters

---@return GpuAdapters
---@private
function GpuAdapters:init()
   local initial = {
      __loaded = false,
      __count = 0,
      DiscreteGpu = nil,
      IntegratedGpu = nil,
      Cpu = nil,
      Other = nil,
   }

   return setmetatable(initial, self)
end

---Enumerate the adapters into `AdapterMap` lookup tables, on first use only.
---
---Not at require time: `enumerate_gpus()` measured ~480ms, against ~1ms for
---every other module combined, and it ran on every config load (GUI start,
---Ctrl+Shift+R, auto-reload) even though only the WebGpu front end reads the
---answer. It also wakes the dGPU on Optimus.
---
---`wezterm.gui` is nil inside `wezterm-mux-server`, which evaluates this very
---same config file. Calling `enumerate_gpus()` there raises while the config is
---still being built, and WezTerm answers by discarding the ENTIRE config and
---falling back to its built-in defaults -- silently, with nothing in the server
---log. The visible symptom is `wezterm connect mux` handing you cmd.exe panes
---in a workspace called "default" instead of your shell in "main".
---An empty list is safe: `pick_manual` then returns nil (letting WezTerm
---choose), and the mux server never renders anything anyway.
---@private
function GpuAdapters:_load()
   if self.__loaded then
      return
   end
   self.__loaded = true

   local enumerated = wezterm.gui and wezterm.gui.enumerate_gpus() or {}
   self.__count = #enumerated
   for _, adapter in ipairs(enumerated) do
      if not self[adapter.device_type] then
         self[adapter.device_type] = {}
      end
      self[adapter.device_type][adapter.backend] = adapter
   end
end

---Manually pick the adapter based on the backend and device type.
---If the adapter is not found, it will return nil and lets Wezterm decide the best adapter.
---@param backend WeztermGPUBackend
---@param device_type WeztermGPUDeviceType
---@return WeztermGPUAdapter|nil
function GpuAdapters:pick_manual(backend, device_type)
   self:_load()

   -- Nothing enumerated at all is the mux server, not a missing GPU.
   if self.__count == 0 then
      return nil
   end

   local adapters_options = self[device_type]

   if not adapters_options then
      wezterm.log_error('No GPU adapters found. Using Default Adapter.')
      return nil
   end

   local adapter_choice = adapters_options[backend]

   if not adapter_choice then
      wezterm.log_error('Preferred backend not available. Using Default Adapter.')
      return nil
   end

   return adapter_choice
end

return GpuAdapters:init()
