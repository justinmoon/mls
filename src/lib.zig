const std = @import("std");

const c = @cImport({
    @cInclude("openmls_ffi.h");
});

pub const Error = error{
    NullProvider,
    SmoketestFailed,
};

pub const Provider = *anyopaque;

fn statusToError(status: c.openmls_status_t) Error!void {
    if (status != c.OPENMLS_STATUS_OK) return Error.SmoketestFailed;
}

pub fn version() []const u8 {
    const raw = c.openmls_ffi_version();
    if (raw == null) return &[_]u8{};
    const sentinel_ptr: [*:0]const u8 = @ptrCast(raw.?);
    return std.mem.span(sentinel_ptr);
}

pub fn smoketest() Error!void {
    try statusToError(c.openmls_ffi_smoketest());
}

pub fn providerNewDefault() Error!Provider {
    const ptr = c.openmls_ffi_provider_new_default();
    if (ptr == null) return Error.NullProvider;
    return ptr;
}

pub fn providerFree(provider: ?Provider) void {
    if (provider) |p| {
        c.openmls_ffi_provider_free(p);
    }
}

pub fn bufferFromSlice(slice: []const u8) c.OpenmlsFfiBuffer {
    return .{ .data = @constCast(slice.ptr), .len = slice.len };
}

pub fn bufferDeinit(buffer: c.OpenmlsFfiBuffer) void {
    c.openmls_ffi_buffer_free(buffer);
}

pub fn initEmptyBuffer(buffer: *c.OpenmlsFfiBuffer) error{BufferInitFailed}!void {
    const rc = c.openmls_ffi_buffer_init_empty(buffer);
    if (rc != 0) return error.BufferInitFailed;
}
