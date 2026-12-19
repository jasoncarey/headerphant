/**
 * @file arena.h
 * @author you
 * @brief Arena allocator exercise.
 *
 * An 'arena' is a fancy pants term for a bunch of memory
 * that shares the same lifetime. Meaning when that memory
 * needs to be freed, all of them will be freed at the exact
 * same time. Roughly, an arena works by allocating a big chunk
 * of memory right up front. It then hands out smaller chunks of
 * that as needed, without having to do any more allocations.
 *
 * The benefit is that instead of freeing every object
 * individually with like, 5,000 free() calls, you can deallocate
 * everything all at once with just a pointer reset. Freeing the
 * underlying memory is also just one free() call.
 *
 * They see use in video games for example, as each frame could
 * contain a bunch of objects that need to be thrown out after
 * the frame is rendered, all at the same time.
 *
 * An arena is nothing more than a big chunk of memory that
 * is then handed out in smaller chunks, and all you have to do
 * is keep track of how much has been handed out so far :)
 */

#pragma once

#include <stdbool.h>
#include <stddef.h>
// mine: i need malloc
#include <stdlib.h>

typedef enum {
  ARENA_ERR_OK,
  ARENA_ERR_ALLOC,
} arena_err_e;

/**
 * @brief Fixed-capacity arena that releases allocations together.
 * @req
 * - `arena_err_e err`: Status of the last call, including `ARENA_ERR_OK`.
 * - `size_t n`: Capacity in bytes.
 * - `size_t len`: Bytes allocated since initialization or reset.
 */
typedef struct arena_s arena_t;

// mine: size_t is an unsigned integer coming from stddef
struct arena_s {
  arena_err_e err;
  size_t n;
  size_t len;
  // mine: the memory we allocate for the arena wont necessarily be near it so i
  // need to tell it where its memory is
  unsigned char *buffer;
};

/**
 * @brief Initialize an empty arena in caller-provided storage.
 * @param[out] are Arena to initialize.
 * @param[in] n Capacity in bytes.
 * @post err is ARENA_ERR_ALLOC if backing storage cannot be allocated.
 */
static inline void arena_pinit(arena_t *const are, const size_t n) {
  // mine: initialize everything on both paths, if we dont do this for buffer
  // then destroy(arena) could nuke some random mem
  unsigned char *buffer = malloc(n);
  are->buffer = buffer;
  are->len = 0;

  if (buffer == NULL) {
    are->err = ARENA_ERR_ALLOC;
    are->n = 0;
    return;
  }

  are->err = ARENA_ERR_OK;
  are->n = n;
}

/**
 * @brief Initialize an empty arena.
 * @param[in] n Capacity in bytes.
 * @return Arena to release with arena_destroy(are, true), or NULL if the arena
 * object cannot be allocated.
 * @post On backing storage allocation failure, the returned arena has err set
 * to ARENA_ERR_ALLOC.
 */
static inline arena_t *arena_init(const size_t n) {
  arena_t *arena = malloc(sizeof *arena);
  if (arena == NULL) {
    return NULL;
  }

  arena_pinit(arena, n);
  return arena;
}

/**
 * @brief Discard allocations while retaining arena storage.
 * @param[in,out] are Initialized arena.
 * @post Clear len and restore ARENA_ERR_OK. The next allocation reuses the
 * start of the same storage with the full capacity available.
 */
static inline void arena_reset(arena_t *const are) {
  are->len = 0;
  are->err = ARENA_ERR_OK;
}

/**
 * @brief Free the arena's backing storage.
 * @param[in,out] are Initialized arena or NULL.
 * @param[in] free_self Free the arena object if true or reset it if false.
 */
static inline void arena_destroy(arena_t *const are, const bool free_self) {
  // mine: free(NULL) is guaranteed safe but free(are->buffer) is not
  // similar to are.buffer instead of are?.buffer
  if (are == NULL)
    return;

  free(are->buffer);
  are->n = 0;
  are->buffer = NULL;
  arena_reset(are);

  if (free_self) {
    free(are);
  }
}

/**
 * @brief Reserve len bytes until reset or destruction.
 * @param[in,out] are Initialized arena.
 * @param[in] len Number of bytes to reserve.
 * @return Pointer to arena-owned bytes, or NULL if the request does not fit.
 * @post An exact fit succeeds. Increase are->len by the requested byte count on
 * success.
 * @post Even for a request of SIZE_MAX bytes, failure sets ARENA_ERR_ALLOC
 * without changing len, capacity or previous allocations.
 */
static inline void *arena_alloc(arena_t *const are, const size_t len) {
  if (are->buffer == NULL || (len > are->n - are->len)) {
    are->err = ARENA_ERR_ALLOC;
    return NULL;
  }

  size_t offset = are->len;
  are->len += len;
  are->err = ARENA_ERR_OK;
  return are->buffer + offset;
}
