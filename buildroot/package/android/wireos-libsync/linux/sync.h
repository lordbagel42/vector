#ifndef _UAPI_LINUX_SYNC_H
#define _UAPI_LINUX_SYNC_H
#include <linux/ioctl.h>
#include <linux/types.h>
struct sync_merge_data {
	char name[32];
	__s32 fd2;
	__s32 fence;
	__u32 flags;
};
struct sync_pt_info {
	char obj_name[32];
	char driver_name[32];
	__u32 status;
	__u64 timestamp_ns;
	__u64 len;
};
struct sync_fence_info_data {
	char obj_name[32];
	char driver_name[32];
	__u32 status;
	__u32 flags;
	__u64 timestamp_ns;
	__u64 len;
	struct sync_pt_info pt_info[0];
};
#define SYNC_IOC_MAGIC '>'
#define SYNC_IOC_WAIT _IOW(SYNC_IOC_MAGIC, 0, __s32)
#define SYNC_IOC_MERGE _IOWR(SYNC_IOC_MAGIC, 1, struct sync_merge_data)
#define SYNC_IOC_FENCE_INFO _IOWR(SYNC_IOC_MAGIC, 2, struct sync_fence_info_data)
#endif
