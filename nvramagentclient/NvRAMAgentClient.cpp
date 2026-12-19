/*
 * Client for the MTK NvRAMAgent binder service (nvram_agent_binder), ABI
 * compatible with the Nougat libnvramagentclient that the audio and DRM blobs
 * link against. Wire format taken from the blob's BpNvRAMAgent.
 */
#define LOG_TAG "NVRAM"

#include <stdlib.h>
#include <string.h>

#include <binder/IBinder.h>
#include <binder/IServiceManager.h>
#include <binder/Parcel.h>
#include <log/log.h>
#include <utils/Mutex.h>
#include <utils/String16.h>

using namespace android;

namespace {

enum {
    TRANSACTION_readFile = IBinder::FIRST_CALL_TRANSACTION,  // 1
    TRANSACTION_writeFile = 2,
    TRANSACTION_getFileDesSize = 5,
    TRANSACTION_writeFileEx = 6,
};

const String16 kDescriptor("NvRAMAgent");
Mutex gLock;
sp<IBinder> gService;

sp<IBinder> getService() {
    Mutex::Autolock _l(gLock);
    if (gService == nullptr || !gService->isBinderAlive()) {
        gService = defaultServiceManager()->getService(kDescriptor);
        if (gService == nullptr) ALOGE("NvRAMAgentService not published.");
    }
    return gService;
}

// The service replies with a status word first; negative means failure.
bool call(uint32_t code, const Parcel& data, Parcel* reply) {
    sp<IBinder> binder = getService();
    if (binder == nullptr) {
        ALOGE("getNvRAMAgentService failed");
        return false;
    }
    if (binder->transact(code, data, reply, 0) != NO_ERROR) return false;
    return reply->readInt32() >= 0;
}

}  // namespace

class NvRAMAgentClient {
  public:
    NvRAMAgentClient();
    ~NvRAMAgentClient();
    static NvRAMAgentClient* create();
    char* readFile(int file_lid, int& size);
    int writeFile(int file_lid, int size, char* buf);
    int writeFileEx(int file_lid, int rec, int size, char* buf);
    int getFileDesSize(int file_lid, int& rec_size, int& rec_num);
};

NvRAMAgentClient::NvRAMAgentClient() {}
NvRAMAgentClient::~NvRAMAgentClient() {}

NvRAMAgentClient* NvRAMAgentClient::create() {
    return new NvRAMAgentClient();
}

char* NvRAMAgentClient::readFile(int file_lid, int& size) {
    Parcel data, reply;
    data.writeInterfaceToken(kDescriptor);
    data.writeInt32(file_lid);
    size = 0;
    if (!call(TRANSACTION_readFile, data, &reply)) {
        ALOGE("readFile(%d) failed", file_lid);
        return nullptr;
    }
    size = reply.readInt32();
    if (size <= 0) return nullptr;
    char* buf = static_cast<char*>(malloc(size));
    if (buf == nullptr || reply.read(buf, size) != NO_ERROR) {
        free(buf);
        size = 0;
        return nullptr;
    }
    return buf;
}

int NvRAMAgentClient::writeFile(int file_lid, int size, char* buf) {
    Parcel data, reply;
    data.writeInterfaceToken(kDescriptor);
    data.writeInt32(file_lid);
    data.writeInt32(size);
    data.write(buf, size);
    if (!call(TRANSACTION_writeFile, data, &reply)) {
        ALOGE("writeFile(%d) failed", file_lid);
        return 0;
    }
    return reply.readInt32();
}

int NvRAMAgentClient::writeFileEx(int file_lid, int rec, int size, char* buf) {
    Parcel data, reply;
    data.writeInterfaceToken(kDescriptor);
    data.writeInt32(file_lid);
    data.writeInt32(rec);
    data.writeInt32(size);
    data.write(buf, size);
    if (!call(TRANSACTION_writeFileEx, data, &reply)) {
        ALOGE("writeFileEx(%d) failed", file_lid);
        return 0;
    }
    return reply.readInt32();
}

int NvRAMAgentClient::getFileDesSize(int file_lid, int& rec_size, int& rec_num) {
    Parcel data, reply;
    data.writeInterfaceToken(kDescriptor);
    data.writeInt32(file_lid);
    if (!call(TRANSACTION_getFileDesSize, data, &reply)) {
        ALOGE("getFileDesSize(%d) failed", file_lid);
        return 0;
    }
    rec_size = reply.readInt32();
    rec_num = reply.readInt32();
    return 1;
}
