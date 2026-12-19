#include <stdint.h>
#include <unistd.h>
#include <gui/BufferQueue.h>
#include <gui/SurfaceComposerClient.h>
#include <gui/SurfaceControl.h>
#include <android-base/properties.h>
#include <ui/DisplayMode.h>
#include <ui/DisplayState.h>
#include <ui/Fence.h>

using android::PixelFormat;
using android::SurfaceComposerClient;
using android::SurfaceControl;
using android::String8;
using android::sp;
using android::BufferQueue;
using android::Fence;
using android::IBinder;
using android::IGraphicBufferConsumer;
using android::IGraphicBufferProducer;

/* Fence is LightRefBase (int32 refcount) followed by the fence fd. */
static_assert(sizeof(Fence) == 2 * sizeof(int32_t), "unexpected android::Fence layout");

extern "C"
{
    /* android::SurfaceControl:setLayer*/
    void _ZN7android14SurfaceControl8setLayerEj(uint32_t) {}
    void _ZN7android14SurfaceControl8setLayerEi(int32_t layer) {
        _ZN7android14SurfaceControl8setLayerEj(static_cast<uint32_t>(layer));
    }

    /* Nougat SurfaceComposerClient::createSurface(name, w, h, format, flags);
     * Oreo added parent, windowType and ownerUid (all defaulted). */
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wreturn-type-c-linkage"
    sp<SurfaceControl> _ZN7android21SurfaceComposerClient13createSurfaceERKNS_7String8Ejjij(
            SurfaceComposerClient* client, const String8& name, uint32_t w, uint32_t h,
            PixelFormat format, uint32_t flags) {
        return client->createSurface(name, w, h, format, flags);
    }

    /* Nougat SurfaceComposerClient::getBuiltInDisplay(id); Q uses display tokens,
     * 24 has no getInternalDisplayToken(): the first physical display is internal. */
    sp<IBinder> _ZN7android21SurfaceComposerClient17getBuiltInDisplayEi(int32_t id) {
        if (id != 0) return nullptr;
        const auto ids = SurfaceComposerClient::getPhysicalDisplayIds();
        return ids.empty() ? nullptr : SurfaceComposerClient::getPhysicalDisplayToken(ids.front());
    }
#pragma clang diagnostic pop

    /* Nougat SurfaceComposerClient::getDisplayInfo(display, DisplayInfo*), used by
     * libgui_ext (MTK OMX decoders). Gone since R; rebuilt from the display mode
     * and state. Nougat's DisplayInfo has no newer fields, so fill it by layout. */
    struct NougatDisplayInfo {
        uint32_t w;
        uint32_t h;
        float xdpi;
        float ydpi;
        float fps;
        float density;
        uint8_t orientation;
        bool secure;
        int64_t appVsyncOffset;
        int64_t presentationDeadline;
    };
    static_assert(sizeof(NougatDisplayInfo) == 48, "unexpected Nougat DisplayInfo layout");

    android::status_t _ZN7android21SurfaceComposerClient14getDisplayInfoERKNS_2spINS_7IBinderEEEPNS_11DisplayInfoE(
            const sp<IBinder>& display, NougatDisplayInfo* info) {
        if (display == nullptr || info == nullptr) return android::BAD_VALUE;
        android::ui::DisplayMode mode;
        android::status_t err = SurfaceComposerClient::getActiveDisplayMode(display, &mode);
        if (err != android::NO_ERROR) return err;
        android::ui::DisplayState state;
        if (SurfaceComposerClient::getDisplayState(display, &state) != android::NO_ERROR) {
            state.orientation = android::ui::ROTATION_0;
        }
        const bool rotated = state.orientation == android::ui::ROTATION_90 ||
                state.orientation == android::ui::ROTATION_270;
        info->w = rotated ? mode.resolution.height : mode.resolution.width;
        info->h = rotated ? mode.resolution.width : mode.resolution.height;
        info->xdpi = mode.xDpi;
        info->ydpi = mode.yDpi;
        info->fps = mode.peakRefreshRate;
        info->density = android::base::GetIntProperty("ro.sf.lcd_density", 160) / 160.0f;
        info->orientation = static_cast<uint8_t>(state.orientation);
        info->secure = true;
        info->appVsyncOffset = mode.appVsyncOffset;
        info->presentationDeadline = mode.presentationDeadline;
        return android::NO_ERROR;
    }

    /* Fence::~Fence() is inline in Q, closes the fd held after the refcount. */
    void _ZN7android5FenceD1Ev(Fence* fence) {
        int32_t* fields = reinterpret_cast<int32_t*>(fence);
        if (fields[1] >= 0) {
            close(fields[1]);
        }
    }

    /* Nougat BufferQueue::createBufferQueue(producer, consumer, allocator);
     * IGraphicBufferAlloc is gone, buffers are allocated through gralloc. */
    void _ZN7android11BufferQueue17createBufferQueueEPNS_2spINS_22IGraphicBufferProducerEEEPNS1_INS_22IGraphicBufferConsumerEEERKNS1_INS_19IGraphicBufferAllocEEE(
            sp<IGraphicBufferProducer>* outProducer, sp<IGraphicBufferConsumer>* outConsumer,
            const void* /* allocator */) {
        BufferQueue::createBufferQueue(outProducer, outConsumer);
    }
}
