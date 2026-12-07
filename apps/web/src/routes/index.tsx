import { queryOptions, useQuery } from '@tanstack/react-query';
import { createFileRoute } from '@tanstack/react-router';

const starterStatusQueryOptions = queryOptions({
  queryKey: ['starter-status'],
  queryFn: () => ({
    app: '@repo/web',
    repo: 'quick_setup_for_web',
    status: 'ready',
  }),
});

export const Route = createFileRoute('/')({
  loader: ({ context }) => context.queryClient.ensureQueryData(starterStatusQueryOptions),
  component: HomePage,
});

function HomePage() {
  const initialData = Route.useLoaderData();
  const { data } = useQuery({
    ...starterStatusQueryOptions,
    initialData,
  });

  return (
    <main>
      <h1>{data.repo}</h1>
      <p>
        Starter app <code>{data.app}</code> is running with TanStack Start (SSR), TanStack Router,
        and TanStack Query ({data.status}).
      </p>
      <p>
        Health check endpoint: <a href="/api/health">/api/health</a>
      </p>
    </main>
  );
}
