// lec05_01: 스레드 전역 번호 매크로 헤더 (GRID_1D_TID, GRID_2D_TID ...)

// grid dimension
#define GDIM_X gridDim.x
#define GDIM_Y gridDim.y
#define GDIM_Z gridDim.z

// block index
#define BID_X blockIdx.x
#define BID_Y blockIdx.y
#define BID_Z blockIdx.z

// block dimension
#define BDIM_X blockDim.x
#define BDIM_Y blockDim.y
#define BDIM_Z blockDim.z

// thread index
#define TID_X threadIdx.x
#define TID_Y threadIdx.y
#define TID_Z threadIdx.z

// the number of threads in a block
#define NUM_THREAD_IN_BLOCK BDIM_X * BDIM_Y * BDIM_Z

// thread global id in block
#define BLOCK_2D_TID TID_Y * BDIM_X + TID_X
#define BLOCK_3D_TID TID_Z * (BDIM_Y * BDIM_X) + BLOCK_2D_TID

// thread global id in grid
#define GRID_1D_TID BID_X * NUM_THREAD_IN_BLOCK + BLOCK_3D_TID
#define GRID_2D_TID BID_Y * (GDIM_X * NUM_THREAD_IN_BLOCK) + GRID_1D_TID
#define GRID_3D_TID BID_Z * (GDIM_Y * GDIM_X * NUM_THREAD_IN_BLOCK) + GRID_2D_TID
